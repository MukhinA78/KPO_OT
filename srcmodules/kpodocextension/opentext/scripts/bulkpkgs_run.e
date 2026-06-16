/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_bulkpkgs=bulkpkgsagent

[bulkpkgsagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
timeout=5000
info=.\config\opentext.ini;bulkpkgsagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\bulkpkgs_run.e
#CRON=0 1 * * *
#CRON=0,5,10,15,20,25,30,35,40,45,50,55 * * * *
SleepIntervalSec=300

* @return {Dynamic}
*/
function Dynamic JobScript(assoc params, dynamic notCtxOut)
	
	frame agentFrame
	dynamic single = $Kernel.Mutex.New("KPODOCEXTENSION::BulkPkgs")
	if single
		echo(Date.now(), " Start processing")
		assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
		object prgCtx = p.prgCtx
		assoc res = KPODOCEXTENSION::Utils::BulkUtils.processesBulkPkgQueue(prgCtx)
		while length(res.processedDocs) > 0
			res = KPODOCEXTENSION::Utils::BulkUtils.processesBulkPkgQueue(prgCtx)
			echo(Date.now(), res)
		end
		echo(Date.now(), " End processing ", res)
	end
	return 0
end


