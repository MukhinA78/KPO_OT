package KPOMARKETING::EventScripts

public Object ConvertPDF inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_ConvertDocToPDF = 'KPO: Marketing: Convert doc to pdf'
	public		String	fKPO_ConvertXlsToPDF = 'KPO: Marketing: Convert xls to pdf'
	public		String  fKPO_ConvertExcelInFolderToPdfBySpire = 'KPO: Marketing: Convert xls to pdf by Spire'
	public		String	fKPO_ConvertAttachmentsXlsToPDF = 'KPO: Marketing: Convert xls to pdf in attachments'
	public		String	fKPO_ConvertAttachmentsXlsSheetToPDF = 'KPO: Marketing: Convert xls sheet to pdf in attachments'
	
	Script KPO_ConvertDocToPDF
		
		function Assoc ConvertDocToPDFExecute(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFDoc( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
		
	Script KPO_ConvertXlsToPDF
		
		function Assoc ConvertXlsToPDFExecute(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFXls( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
		
	Script KPO_ConvertAttachmentsXlsSheetToPDF

		function Assoc ConvertExcelSheetToPdfBySpireExecute(\
			Object			prgCtx,\ // Program session
			WAPIWORK		work,\ // Work object
			Integer			workID,\ // Work identifier
			Integer			subWorkID,\ // SubWork identifier
			Integer			taskID,\ // Task identifier
			Integer			returnSubWorkID,\ // Return subWork identifier
			Integer			returnTaskID,\ // Return task identifier
			Dynamic			extraData )		  // Extra data
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFXlsSheetBySpire( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
	
	Script KPO_ConvertExcelInFolderToPdfBySpire
		
		function Assoc ConvertExcelInFolderToPdfBySpireExecute(\
			Object			prgCtx,\ // Program session
			WAPIWORK		work,\ // Work object
			Integer			workID,\ // Work identifier
			Integer			subWorkID,\ // SubWork identifier
			Integer			taskID,\ // Task identifier
			Integer			returnSubWorkID,\ // Return subWork identifier
			Integer			returnTaskID,\ // Return task identifier
			Dynamic			extraData )		  // Extra data
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFXlsBySpire( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
		
	Script KPO_ConvertAttachmentsXlsToPDF
		
		function Assoc ConvertExcelInAttachmentsToPdfExecute(\
			Object			prgCtx,\ // Program session
			WAPIWORK		work,\ // Work object
			Integer			workID,\ // Work identifier
			Integer			subWorkID,\ // SubWork identifier
			Integer			taskID,\ // Task identifier
			Integer			returnSubWorkID,\ // Return subWork identifier
			Integer			returnTaskID,\ // Return task identifier
			Dynamic			extraData )		  // Extra data
			
			Assoc	retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFXlsAttachBySpire( prgCtx, workID, subWorkID, taskID, work )
			
			return retVal
		end
	endscript
end