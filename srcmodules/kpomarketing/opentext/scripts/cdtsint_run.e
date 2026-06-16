/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_cdtsintpkgs=cdtsintagent

[cdtsintagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
info=.\config\opentext.ini;cdtsintagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\cdtsint_run.e
SleepIntervalSec=30

* @return {Dynamic}
*/
function Dynamic JobScript( \
	Assoc		params, \
	Dynamic		notCtxOut )
	
	Frame agentFrame
	
	assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
	object prgCtx = p.prgCtx
	
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " Start processing")
	Dynamic result = $KPOMARKETING.CdtsLoader.Execute( prgCtx )
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " End processing ", result)
	
	return 0
end