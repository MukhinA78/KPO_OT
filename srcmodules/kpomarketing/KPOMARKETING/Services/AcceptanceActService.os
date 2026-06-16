package KPOMARKETING::Services

public Object AcceptanceActService inherits KPOMARKETING::WorkspaceSubsystem::KPOMarketingWorkspaceSubsystem
	
	override String	NotificationTemplateId = "DAAActSetAttrError"
	override String	CategoryNickName = 'DAA_final_UGC_Category'
	override String	ParentNickName = 'Acts_Of_Acceptance_BW_Folder'
	override String	TemplateNickName = 'DAA_final_UGC_BW_Template'
	override Boolean fEnabled = true
	override String NameService = "AcceptanceActService"
	String ActType_AttrName = "Product/Service"
	
	function String GetDecadeValue( Integer val )
		switch(val)
			case 1
				return "I (1-10 days of month)"
			end
			case 2
				return "II (11-20 days of month)"
			end
			case 3
				return "III (21-last day of month)"
			end
		end
		return undefined
	end
	
	function Assoc GetDeliveryMonth( Object prgCtx, Integer val )
		
		String sqlStr = Str.Format( "select Attr_MonthEng as monthName, Attr_MonthRus as monthNameRus" +
			" from KPO_Marketing_ECP_Period where Attr_RecordID = %1", val)
		Assoc  res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if(!res.OK)
			return res
		end
		
		if( !IsDefined(res.data) || Length(res.data) == 0 )
			return $KPOMARKETING.OK(undefined)
		end
		
		Assoc month = Assoc.FromRecord(res.data[1])
		return $KPOMARKETING.OK(month)
	end
	
	function Assoc GetContractorData( Object prgCtx, String cdtsVal )
		
		string	sqlStr = "select  Attr_ContractNumber as contractNumber, Attr_ContractDate as contractDate, Attr_ContractorID as contractorId" +
			" from KPO_Marketing_AOA_ContractNumber  where Attr_ContractNumber like '%" + cdtsVal + "%'"
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if(!res.OK)
			return res
		end
		
		if( !IsDefined(res.data) || Length(res.data) == 0 )
			return $KPOMARKETING.OK(undefined)
		end
		
		Assoc contractorData = Assoc.FromRecord(res.data[1])
		return $KPOMARKETING.OK(contractorData)
	end
	
	function Assoc GetContractorDetails( Object prgCtx, String contractorId, String contractorNameEng )
		
		/*String sqlStr = Str.Format( "select Attr_ContractorAdresse as adresse, Attr_ContractorNameRus as contractorNameRus, " +
						"Attr_ContractorRepresenterEng as buyerNameEng, Attr_ContractorRepresenterRus as buyerNameRus " +
						"from KPO_Marketing_AOA_Contractor " +
						"where Attr_ContractorNameEng = '%1'", contractorNameEng )*/
		
		String sqlStr = Str.Format( "select top 1 Contractor.Attr_ContractorAdresse as adresse, " + \ 
						"Contractor.Attr_ContractorNameRus as contractorNameRus, " + \ 
						"Signer.Attr_ContractorRepresenterEng as buyerNameEng, " + \ 
						"Signer.Attr_ContractorRepresenterRus as buyerNameRus, " + \
						"Signer.Attr_RecordName as buyer, " + \
						"Signer.Attr_PositionContrRepresenterEng as buyerPosEng, " + \
						"Signer.Attr_PositionContrRepresenterRus as buyerPosRus, " + \
						"Signer.Attr_DocumentEng as buyerDocEng, " + \
						"Signer.Attr_DocumentRus as buyerDocRus " + \
						"from KPO_Marketing_AOA_Contractor Contractor " + \
						"left join KPO_Marketing_AOA_ContractorSigner Signer on Signer.Attr_ContractorID = Contractor.Attr_ContractorID " + \
						"and Signer.Attr_Default = 1 and Signer.showInAttr = 1 " + \
						"where Contractor.Attr_ContractorNameEng = '%1'", contractorNameEng )
		
		if(IsDefined(contractorId))
			//sqlStr += Str.Format(" and Attr_ContractorID = '%1'", contractorId)
			sqlStr += Str.Format(" and Contractor.Attr_ContractorID = '%1'", contractorId)
		end
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if(!res.OK)
			return res
		end
		
		if( !IsDefined(res.data) || Length(res.data) == 0 )
			return $KPOMARKETING.OK(undefined)
		end
		
		Assoc details = Assoc.FromRecord(res.data[1])
		return $KPOMARKETING.OK(details)
	end
	
	function Assoc GetAttrValuesByCdtsData( Object prgCtx, Assoc cdtsAct )
		
		Assoc contractData, contract, monthData, contractNumber	
		String volNet = Str.Format("%1", cdtsAct.NetVolume)
		list volParts = Str.elements( volNet, '.')
		String volTonn = undefined, volKg = undefined, volumeUnit, contractId = undefined
		String decadeVal
		
		if( length( volParts ) > 1 )
			volTonn = volNet
			volKg = volParts[2]
			volumeUnit = "Tons"
		else
			volTonn = volNet
			volumeUnit = "Cm"
		end
		
		if( IsDefined(cdtsAct.ContractNumber))
			Assoc contractDataRes = .GetContractorData(prgCtx, cdtsAct.ContractNumber)
			if(!contractDataRes.ok)
				return contractDataRes
			end
			contractData = contractDataRes.value
			
			if( IsDefined(contractData))
				contractId = contractData.contractorId
				contractNumber = Assoc.CreateFromPairs( "Contract Number", contractData.contractNumber, \
														"Contract Date", contractData.contractDate, \
														"Contractor BIN", contractData.contractorId \
														)
			else
				contractNumber = Assoc.CreateFromPairs( "Contract Number", cdtsAct.ContractNumber )
			end
			contract = Assoc.Merge(contract, contractNumber)
		end
		
		if( IsDefined(cdtsAct.ContractorNameEng))
			Assoc contractDetailsRes = .GetContractorDetails(prgCtx, contractId, cdtsAct.ContractorNameEng)
			if(!contractDetailsRes.ok)
				return contractDetailsRes
			end
			Assoc contractDetails, contractDetailsData = contractDetailsRes.value
			
			if( IsDefined(contractDetailsData))
				contractDetails = Assoc.CreateFromPairs( "Contractor Name Eng", cdtsAct.ContractorNameEng, \
														 "Contractor Addressee", contractDetailsData.adresse, \
														 "Contractor Name Rus", contractDetailsData.contractorNameRus, \
														 "Buyer", contractDetailsData.buyer, \
														 "Buyer Name Eng", contractDetailsData.buyerNameEng, \
														 "Buyer Name Rus", contractDetailsData.buyerNameRus, \
														 
														 "Buyer Position Eng", contractDetailsData.buyerPosEng, \
														 "Buyer Position Rus", contractDetailsData.buyerPosRus, \
														 "Document Eng", contractDetailsData.buyerDocEng, \
														 "Document Rus", contractDetailsData.buyerDocRus \
														)
			else
				contractDetails = Assoc.CreateFromPairs( "Contractor Name Eng", cdtsAct.ContractorNameEng )
			end
			
			contract = Assoc.Merge(contract, contractDetails)
		end
		
		Assoc deliveryIn
		Assoc year = Assoc.CreateFromPairs("Year", Str.Format("%1", cdtsAct.DeliveryInYear))
		
		if(IsDefined(cdtsAct.DeliveryInYear) && cdtsAct.DeliveryInYear > 0)
			deliveryIn = Assoc.Merge(deliveryIn, year)
		end
		
		Assoc monthValRes = .GetDeliveryMonth(prgCtx, cdtsAct.DeliveryInMonth)
		if(!monthValRes.ok)
			return monthValRes
		end
		monthData = monthValRes.value
		
		if(IsDefined(monthData))
			Assoc month = Assoc.CreateFromPairs("Month Eng", monthData.monthName, \
												"Month Rus", monthData.monthNameRus \
												)
			deliveryIn = Assoc.Merge(deliveryIn, month)
		end
		
		decadeVal = .GetDecadeValue(cdtsAct.deliveryDecade)
		Assoc decade = Assoc.CreateFromPairs("Decade", decadeVal)
		if(IsDefined(decadeVal))
			deliveryIn = Assoc.Merge(deliveryIn, decade)
		end
		
		Assoc attrValues = Assoc.CreateFromPairs("Act Number", cdtsAct.ActNumber, \
												 "Act Date", cdtsAct.ActDate, \
												 "Contract", {contract}, \
												 "Volume Unit", volumeUnit, \
												 "Volume Net", volTonn, \
												 "Volume Kg", volKg, \
												 "Delivery In", {deliveryIn}, \
												 "DAA Date", cdtsAct.DateOfAcceptance 
											 )
												 
		Assoc deliveryInSet = Assoc.CreateFromPairs("Delivery In", {deliveryIn})
		if( Length(Assoc.Keys(deliveryIn)) > 0 )
			attrValues = Assoc.Merge(attrValues, deliveryInSet)
		end
		
		Assoc productVal = Assoc.CreateFromPairs(.ActType_AttrName, cdtsAct.ActType)
		if(IsDefined(cdtsAct.ActType))
			attrValues = Assoc.Merge(attrValues, productVal)
		end
		
		return attrValues
		
	end
	
	function String GenerateNameByCdtsData( Assoc actData )
		return Str.Format("DAA/%1/%2", actData.actNumber, Date.DateToString( actData.ActDate, '%Y-%m-%d' ))
	end
	
	function String GetCdtsInfo( Assoc actData )
		return Str.Format("Act number: %1, Act date: %2, ECM name: '%3')", actData.actNumber,
					Date.DateToString( actData.ActDate, '%Y-%m-%d' ), .GenerateNameByCdtsData(actData) )
	end
	
	function void _TestGetDeliveryMonth()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .GetDeliveryMonth(prgCtx, 12)
		
		if(!res.ok)
			echo("test GetDeliveryMonth fail")
			return
		end
		
		echo("test GetDeliveryMonth success")
	end
	
	function void _TestGetContractorData()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .GetContractorData(prgCtx, '95')
		
		if(!res.ok)
			echo("test GetContractorData fail")
			return
		end
		
		echo("test GetContractorData success")
	end
	
	function void _TestGetContractorDetails()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .GetContractorDetails(prgCtx, '921040000053', 'JSC Condensate')
		
		if(!res.ok)
			echo("test GetContractorData fail")
			return
		end
		
		echo("test GetContractorData success")
	end
	
	override function String GetCategoryNickName( Assoc attrValues )
		
		if!IsDefined(attrValues)
			return .CategoryNickName
		end
		
		String actType = attrValues.(.ActType_AttrName)
		if( IsDefined(actType))
			switch(actType)
				case "Karachaganak unstabilised gas condensate"
					return "DAA_final_UGC_Category"
				end
				case "Raw Gas"
					return "Raw_gas_DAA_Category"
				end
				case "Dry Gas Transportation"
					return "DAA_Dry_Gas_Transportation_Category"
				end
				case "Fuel Gas"
					return "DAA_Sweet_fuel_gas_Category"
				end
			end
		end
		
		return .CategoryNickName
	end
	
	override function String GetTemplateNickName( Assoc attrValues )
		
		if!IsDefined(attrValues)
			return .TemplateNickName
		end
		
		String actType = attrValues.(.ActType_AttrName)
		if( IsDefined(actType))
			switch(actType)
				case "Karachaganak unstabilised gas condensate"
					return "DAA_final_UGC_BW_Template" 
				end
				case "Raw Gas"
					return "DAA_Raw_Gas_BW_Template"
				end
				case "Dry Gas Transportation"
					return "DAA_Dry_Gas_Transportation_BW_Template"
				end
				case "Fuel Gas"
					return "DAA_Sweet_Fuel_Gas_BW_Template "
				end
			end
		end
		
		return .TemplateNickName
	end
end