package KPODOCEXTENSION::AuditEvents

public object BulkUploadUpdateAttributes inherits KPODOCEXTENSION::AuditEvents::AuditEvent
	
	override boolean fEnabledToAudit = true
	override boolean fEnabledToRegister = true
	override integer fID = 1100003
	override string fDisplayName = "Bulkupload: Updated revision attributes"
	
end
