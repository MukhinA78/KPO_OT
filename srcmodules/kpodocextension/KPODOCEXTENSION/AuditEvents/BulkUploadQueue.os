package KPODOCEXTENSION::AuditEvents

public object BulkUploadQueue inherits KPODOCEXTENSION::AuditEvents::AuditEvent
	
	override boolean fEnabledToAudit = true
	override boolean fEnabledToRegister = true
	override integer fID = 1100006
	override string fDisplayName = "Bulkupload: Queue event"
	
end
