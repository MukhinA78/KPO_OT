package KPODOCEXTENSION::AuditEvents

public object BulkUploadDocProcessEnd inherits KPODOCEXTENSION::AuditEvents::AuditEvent
	
	override boolean fEnabledToAudit = true
	override boolean fEnabledToRegister = true
	override integer fID = 1100002
	override string fDisplayName = "Bulkupload: Process end"
	
end
