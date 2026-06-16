/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_postpreawardcachesql=postpreawardcachesqlagent

[postpreawardcachesqlagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
info=.\config\opentext.ini;postpreawardcachesqlagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\postPreAwardCacheSQL_run.e
SleepIntervalSec=360

* @return {Dynamic}
*/
function Dynamic JobScript( \
	Assoc		params, \
	Dynamic		notCtxOut )
	
	Dynamic result = $KPOPOSTPREAWARD.Utils.executeStartSQL()
	
	return 0
end