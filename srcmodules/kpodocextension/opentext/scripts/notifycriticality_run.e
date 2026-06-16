/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_notifycriticality=notifycriticalityagent

[notifycriticalityagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
timeout=5000
info=.\config\opentext.ini;notifycriticalityagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\notifycriticality_run.e
CRON=10 0 * * *
SleepIntervalSec=300

* @return {Dynamic}
*/
function Dynamic JobScript( \
	Assoc		params, \
	Dynamic		notCtxOut )
	
	Frame agentFrame
	
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " Start processing")
	Assoc p = $NCOCDOCEXTENTION.UTILS.GetAdminPrgCtx()
	Object prgCtx = p.prgCtx
	Date msgDate = Date.now()
	Assoc res = $NCOCDOCEXTENTION.UTILS.processCtiticalityNotifications(prgCtx, msgDate)
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " End processing ", res)
	
	return 0
end


