/*
* Check for update users personnel numbers
*
* @param {Assoc} params
* @param {Dynamic} notCtxOut
*
opentext.ini section

[loader]
load_notifyrevising=notifyrevisingagent

[notifyrevisingagent]
lib=.\bin\lljob.dll
name=lljob
prio=critical
timeout=5000
info=.\config\opentext.ini;notifyrevisingagent
StartScript=.\scripts\llfull.lxe
JobScript=.\scripts\notifyrevising_run.e
CRON=5 0 * * *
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
	Assoc res = $NCOCDOCEXTENTION.UTILS.processNotificationSending(prgCtx, Date.now())
	echo(Date.DateToString(Date.now(), "%Y-%m-%d %H:%M:%S"), " End processing ", res)
	
	return 0
end


