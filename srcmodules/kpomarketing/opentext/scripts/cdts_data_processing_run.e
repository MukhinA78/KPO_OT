/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_cdtsintdatapkgs=cdtsdataagent

[cdtsdataagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
info=.\config\opentext.ini;cdtsdataagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\cdts_data_processing_run.e
SleepIntervalSec=60

* @return {Dynamic}
*/
function Dynamic JobScript( \
	Assoc		params, \
	Dynamic		notCtxOut )
	
	Frame agentFrame
	
	assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
	object prgCtx = p.prgCtx
	
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " Start processing")
	Dynamic result = $KPOMARKETING.CdtsProcessor.Execute( prgCtx )
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " End processing ", result)
	
	return 0
end