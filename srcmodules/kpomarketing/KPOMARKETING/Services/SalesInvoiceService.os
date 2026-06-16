package KPOMARKETING::Services

public Object SalesInvoiceService inherits KPOMARKETING::WorkspaceSubsystem::KPOMarketingWorkspaceSubsystem
	
	override String	NotificationTemplateId = "SalesInvoiceSetAttrError"	
	override String	CategoryNickName = 'Sales_Invoice_Category'
	override String	ParentNickName = 'Sales_Invoice_BW_Folder'
	override String	TemplateNickName = 'Sales_Invoice_BW_Template'
	override String	AttachmentFolderName = "Invoice"
	override Boolean fEnabled = true
	override String NameService = "SalesInvoiceService"
	String 	StatusInitialInputValue = "Initial Input"
	
	function Assoc GetAttrValuesByCdtsData( Assoc cdtsInvoice, String tenant )
		
		Assoc turnoverDate = Assoc.CreateFromPairs("Turnover Date", cdtsInvoice.TurnoverDate)
		Assoc attrValues = Assoc.CreateFromPairs("No", Str.Format("%1", cdtsInvoice.InvoiceNumber), \
												 "Date", cdtsInvoice.InvoiceDate, \
												 "Payment Due Date", cdtsInvoice.DueDate, \
												 "Price", Str.Format("%1", cdtsInvoice.InvoiceAmount), \
												 "Volume Net(BBL)", cdtsInvoice.Volume, \
												 "Route", tenant, \
												 "Cargo Value", Str.Format("%1", cdtsInvoice.CargoValue), \
												 "Company Name", Str.Format("%1", cdtsInvoice.CompanyName) \
												 )
												 
		if( IsDefined(cdtsInvoice.TurnoverDate))
			attrValues = Assoc.Merge(attrValues, turnoverDate)
		end
		
		return attrValues
	end
	
	function String GenerateNameByCdtsData( Assoc invoiceData, String tenant )
		return Str.Format("Invoice/%1/%2/%3/%4", tenant, invoiceData.InvoiceNumber,
								  Date.DateToString( invoiceData.InvoiceDate, '%Y-%m-%d' ), invoiceData.CompanyName)
	end
	
	function String GetCdtsInfo( Assoc invoiceData, String tenant )
		return Str.Format("Invoice number: %1, Date: %2, ECM name: '%3')", invoiceData.InvoiceNumber,
					Date.DateToString( invoiceData.InvoiceDate, '%Y-%m-%d' ), .GenerateNameByCdtsData(invoiceData, tenant) )
	end
	
	function void _TestCreateAndUpdateDoc()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		//test data
		String testFilePath = 'E:\tn_temp\invoices'
		String fileName = "test.xlsx"
		
		Assoc attrValues
		Assoc cdtsInvoice
		cdtsInvoice.Id = 363		
		cdtsInvoice.InvoiceNumber = 12
		cdtsInvoice.InvoiceAmount = 39.406
		cdtsInvoice.InvoiceDate = Date.Now()
		cdtsInvoice.DueDate =  Date.Now()
		cdtsInvoice.Volume = 405760
		cdtsInvoice.TurnoverDate =  Date.Now()
		cdtsInvoice.CargoValue = 15989378.5600
		
		attrValues = .GetAttrValuesByCdtsData(cdtsInvoice, 'test')
		string pName = .GenerateNameByCdtsData(cdtsInvoice, 'test')
		
		//create workspace
		Assoc res = .Create(prgCtx, attrValues, pName)
		Dynamic bwCreatedNodeId
		
		if(res.ok)
			bwCreatedNodeId=res.value.bwNodeId
		else
			echo("create workspace")
			return
		end
		
		//file data
		Bytes data
		//Dynamic bwCreatedNodeId = 7641444	
		string filePath = str.Format("%1\%2", testFilePath, fileName)
		File f = File.Open( filePath, File.ReadBinMode )
		data = File.ReadBytes(f, f.pSize) 
		File.Close( f )
		string base64 = Bytes.ToBase64( data )
		
		Dynamic attachNode
		Assoc getAttachContent, attachContent
		
		//create attachment
		res = .CreateAttachmentFromBase64(prgCtx, bwCreatedNodeId, fileName, base64)
		
		if(res.ok)
			//add new version
			attachNode = res.Value
			
			getAttachContent = $KPOMARKETING.CdtsApiUtils.GetAttachment(prgCtx, 363, "Cpc")
			if(getAttachContent.ok)
				attachContent = getAttachContent.value
				.AddDocVersionFromBase64(prgCtx, attachNode, fileName, base64)
				.AddDocVersionFromBase64(prgCtx, attachNode, attachContent.FileName, attachContent.Base64 )
			end
		end
		echo("success")
	end
	
	function void _TestUpdateInvoice()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc cdtsInvoice
		cdtsInvoice.Id = 363		
		cdtsInvoice.InvoiceNumber = 12
		cdtsInvoice.InvoiceAmount = 39.406
		cdtsInvoice.InvoiceDate = Date.Now()
		cdtsInvoice.DueDate =  Date.Now()
		cdtsInvoice.Volume = 405760
		cdtsInvoice.TurnoverDate =  Date.Now()
		cdtsInvoice.CargoValue = 15989378.5600
		
		Assoc attrValues = Assoc.CreateFromPairs("No", str.Format("%1", cdtsInvoice.InvoiceNumber), \
												 "Date", cdtsInvoice.InvoiceDate, \
												 "Payment Due Date", cdtsInvoice.DueDate, \
												 "Price", str.Format("%1", cdtsInvoice.InvoiceAmount), \
												 "Volume", cdtsInvoice.Volume, \
												 "Turnover Date", cdtsInvoice.TurnoverDate, \
												 "Cargo Value", str.Format("%1", cdtsInvoice.CargoValue) \ 
												 )
		
		string pName = Str.Format("Invoice/%1/%2", cdtsInvoice.InvoiceNumber, Date.DateToString( cdtsInvoice.InvoiceDate, '%Y-%m-%d' ))	
		//create workspace
		Assoc res = .Create(prgCtx, attrValues, pName)
		
		Dynamic bwCreatedNodeId
		if(res.ok)
			bwCreatedNodeId=res.value.bwNodeId
		end
		
		Date now = Date.Now()
		Integer dateDays = Date.DateInteger( now )
		Integer laterDays = dateDays + 1
		Date	tomorrow = Date.DateInteger( now, laterDays )
		Assoc updateAttrValues = Assoc.CreateFromPairs("No", str.Format("%1", (cdtsInvoice.InvoiceNumber + 10)), \
												 "Date", tomorrow, \
												 "Payment Due Date", tomorrow, \
												 "Price", str.Format("%1", (cdtsInvoice.InvoiceAmount + 1000)), \
												 "Volume", (cdtsInvoice.Volume*10), \
												 "Turnover Date", tomorrow, \
												 "Cargo Value", str.Format("%1", (cdtsInvoice.CargoValue + 500)) \
												 )
		res = .Update(prgCtx, bwCreatedNodeId, updateAttrValues)
		echo('_TestUpdateInvoice')
	end
	
	function void _TestUpdateAttach()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		//test data
		Dynamic attachContent, nodeId = 7791573
		DAPINODE bwNode, attachNode
		List attaches	
		
		bwNode = DAPI.GetNodeByID(prgCtx.DapiSess(), -nodeId)
		if IsError(bwNode)
			echo('Fail')
			return 
		end
		
		Assoc getAttachContent = $KPOMARKETING.CdtsApiUtils.GetAttachment(prgCtx, 363, "Cpc")
		if(!getAttachContent.ok)
			echo('Fail')
			return
		end
		attachContent = getAttachContent.value
		
		Assoc res = $KPOMARKETING.NodeUtils.GetNodeChildsByFolderName(prgCtx, .AttachmentFolderName, bwNode )
		
		if(!res.ok)
			echo('Fail')
			return
		end
		attaches = res.value
		
		if( Length(attaches) == 0)
			//create attaches
			res = .CreateAttachmentFromBase64(prgCtx, nodeId, attachContent.FileName, attachContent.Base64)
			echo('Not found attachment for update')
		else
			attachNode = attaches[1]
			//update attaches
			res = .AddDocVersionFromBase64(prgCtx, attachNode, attachContent.FileName, attachContent.Base64)
			if(!res.ok)
				
				string encodeBase64 = Str.Encode(attachContent.Base64)
				res = .AddDocVersionFromBase64(prgCtx, attachNode, attachContent.FileName, encodeBase64)
			end
		end
		echo('Success')
	end
end