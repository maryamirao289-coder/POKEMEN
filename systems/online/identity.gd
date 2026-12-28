extends RefCounted
# Device credentials are private to one normalized endpoint. They never
# appear in the invite, copied team, match replay, adventure save or URL.
const Wire=preload("res://systems/online/wire.gd")
var path=""
var accounts={}
var last=""
var avatar=1
var saved_avatar=0
var locked=false
var digest=""
var backup=false
var single_copy=false

func _init(db,filename):
	path=filename
	if not path:return
	digest=current()
	for ext in ["",".bak"]:
		if not FileAccess.file_exists(path+ext):continue
		locked=true
		var f=FileAccess.open(path+ext,FileAccess.READ)
		if not f or f.get_length()>Wire.MAX_REPLY:continue
		var record=Wire.decode(f.get_buffer(f.get_length()))
		f.close()
		# An older game must leave newer identity data intact, even when an
		# older recovery file is present.
		if record.get("version") is int and record.version>1:return
		if record.get("version")!=1 or not record.get("accounts") is Dictionary:continue
		if record.get("last") not in record.accounts or record.get("avatar") not in range(1,db.dex.size()+1):continue
		if not record.accounts.keys().all(func(name):return name and Wire.endpoint(name)==name and Wire.hex(record.accounts[name],64)):continue
		accounts=record.accounts
		last=record.last
		avatar=record.avatar
		saved_avatar=avatar
		backup=not ext.is_empty()
		locked=false
		break

func current():
	return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""

# A normal file rotation omits the very server that just got its first
# credential. Verify a second copy before relying on the next login to
# rotate the file. Never replace a good recovery copy with a partial one.
func copy_accounts():
	var main=ProjectSettings.globalize_path(path)
	var temp=main+".bak.tmp"
	if DirAccess.copy_absolute(main,temp)!=OK:return false
	if FileAccess.get_sha256(temp)==digest and current()==digest and DirAccess.rename_absolute(temp,main+".bak")==OK:
		return true
	DirAccess.remove_absolute(temp)
	return false

func for_server(url):
	if locked or not url or Wire.endpoint(url)!=url:return ""
	if path and current()!=digest:
		locked=true
		return ""
	var key=accounts.get(url,"")
	if key and last==url and saved_avatar==avatar and not backup:
		if path and (single_copy or not FileAccess.file_exists(path+".bak")):single_copy=not copy_accounts()
		return key
	var fresh=not key
	var next=accounts.duplicate()
	if not key:
		key=Wire.token()
		next[url]=key
	if not path:
		accounts=next
		last=url
		saved_avatar=avatar
		return key
	var data=JSON.stringify({"version":1,"last":url,"accounts":next,"avatar":avatar})
	if data.length()>Wire.MAX_REPLY:return ""
	var tmp=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not tmp:return ""
	tmp.store_string(data)
	tmp.flush()
	tmp.close()
	if FileAccess.get_file_as_string(path+".tmp")!=data or current()!=digest:return ""
	var main=ProjectSettings.globalize_path(path)
	if not backup and digest and DirAccess.rename_absolute(main,main+".bak")!=OK:return ""
	if DirAccess.rename_absolute(main+".tmp",main)!=OK:
		if not backup and digest:DirAccess.rename_absolute(main+".bak",main)
		return ""
	digest=current()
	if digest!=data.sha256_text():
		locked=true
		return ""
	backup=false
	accounts=next
	saved_avatar=avatar
	last=url
	single_copy=false
	if fresh or not FileAccess.file_exists(path+".bak"):single_copy=not copy_accounts()
	return key
