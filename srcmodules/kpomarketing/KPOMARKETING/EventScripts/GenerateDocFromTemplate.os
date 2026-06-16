package KPOMARKETING::EventScripts

public Object GenerateDocFromTemplate inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_GenerateDocFromTemplate = 'KPO: Marketing: Generate document from template'
	public		String	fKPO_GenerateDocFromTemplatePost = 'KPO: Marketing: Generate document from template Post'
	
	Script KPO_GenerateDocFromTemplate
		
		function Assoc GenerateDocFromTemplateExecute(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGenerateTemplateDoc( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
	
	Script KPO_GenerateDocFromTemplatePost
		
		function Assoc GenerateDocFromTemplateExecutePost(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGenerateTemplateDocPost( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
		
	endscript
end