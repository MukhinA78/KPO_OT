package KPOINTEGRATIONS::RESTAPIMap

public Object ExternalApproval inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	
	override list fMap = {  
		{ 'POST	  | api/v2/externalapproval/SendEmail/{1}/{2}',		 'externalapproval|SendEmail|wf_id|{1}|step_id|{2}'},
		{ 'GET	  | api/v2/externalapproval/GetStatus/{1}/{2}',		 'externalapproval|GetStatus|wf_id|{1}|step_id|{2}'}
	}
end
