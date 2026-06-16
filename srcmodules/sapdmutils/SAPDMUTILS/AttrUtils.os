package SAPDMUTILS

public object AttrUtils inherits SAPDMUTILS::SapdmutilsRoot

	public		Integer	fRightTypeN = 1
	public		Integer	fRightTypeRO = 2
	public		Integer	fRightTypeRW = 3


	/*
	Author: Oleg Khripko
	Purpose: 
	*/
	
	public function Assoc FindAttributeValue(Object prgCtx, DAPINODE node, String CategoryName, String AttributeName )
		Assoc		result = Assoc.CreateAssoc()
					result.ok = false
	
		Dynamic		attribute, attributeval
		Integer 	i
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		Assoc		AttrDataAssoc = llnode.NodeCategoriesGet(node)
		
		if AttrDataAssoc.ok
			Frame 	AttrData = AttrDataAssoc.AttrData
			Integer j = length( AttrData.fDefinitions )
			
			for i = 1 to j
			 if IsFeature( AttrData.fDefinitions[i], 'DisplayName' )
				
				if CategoryName == AttrData.fDefinitions[i].DisplayName
					for attribute in AttrData.fDefinitions[i].Children
						if  attribute.DisplayName == AttributeName
							integer id = attribute.ID
							for attributeval in AttrData.fData[i].Values[1]
								if attributeval.ID == id
									result.OK = true
									result.AttributeID = id
									result.Value = attributeval.Values
									break
								end
							end 
								
						end
					end
					
				end
	
			 end
			end
	
		end
		
		return result
	end

	/*
	Author: Oleg Khripko
	Purpose: ???????? ????????? ??????? ?? ??????? ??????????? ??????? ? ????????? ????????? ??? ?????????? ????????
	*/
	
	public function RecArray GetAttrAccess( Object prgCtx, String catName, String attrName, Integer unitId=-1 )
		RecArray	retVal
		
		String		sqlStr  = "SELECT aa.*, (select gt.value from SAPDM_GROUP_TYPE gt where gt.system_id=aa.groupcode_id) GROUPCODE FROM sapdm_attr_access aa "
					sqlStr += " INNER JOIN sapdm_csattributes a ON a.attrcode = aa.attrcode_id "
					sqlStr += " WHERE a.categoryname=:A1 AND a.attrname=:A2"
		retVal = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, catName, attrName)
		retVal = isError(retVal) ?undefined :retVal
		
		return retVal
	end 

	/*
	Author: Oleg Khripko
	Purpose: ????????? ???????? ???????? ????????? ??? ?????????? ????????? ?? ???? ????????
	*/
	
	public function String GetAttributeValue( Object prgCtx, DAPINODE doc, String attrCode )
		//**Class Reference Declaration
		Object		attr =$sapdmpatches.AttrUtils
		
		//**???????? ???????? ???????? ????????? ?? ??? ????
		Assoc	attribute = attr.GetNamesByAttrCode( PrgCtx, attrCode )
		//**???????? ??????, ?????????? ???????? ????????
		Assoc 	attrAssoc = attribute.ok ?attr.FindAttributeValue( PrgCtx, doc, attribute.CategoryName, attribute.AttrName ) :undefined
		//**???????? ???????????? ???????? ????????
		String	attrValue = isDefined(attrAssoc) && attrAssoc.ok ?attrAssoc.Value[1] :undefined
		
		return attrValue
	end

	
	
	public function Assoc GetNamesByAttrCode( Object prgctx, String attrcode)
		//**???????????? ????????
		Assoc		result = Assoc.CreateAssoc()
					result.CategoryName = ''
					result.AttrName = ''
					result.ok = false
		
		CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection
	
		Integer		attrcodeid
		String		sqlStr = "SELECT SYSTEM_ID AS id FROM SAPDM_CSATTRIBUTECODES WHERE upper(ATTRCODE)=upper(:A1)"
		Dynamic		dbResults = CAPI.Exec( LLConnect, sqlStr, attrcode )
		
		if IsNotError( dbResults ) && Length( dbResults ) > 0
			attrcodeid = dbResults[1].id
			
			sqlStr = "SELECT CATEGORYNAME AS catname, ATTRNAME as attrname FROM SAPDM_CSATTRIBUTES WHERE attrcode=:A1"
			dbResults = CAPI.Exec( LLConnect, sqlStr, attrcodeid )
			
			if IsNotError( dbResults ) && Length( dbResults ) > 0
				result.CategoryName = dbResults[1].catname
				result.AttrName = dbResults[1].attrname
				result.ok = true
			end
		end
	
		return result
	end

	/*
	Author: Oleg Khripko
	Purpose: ?????????? ???????? ???????? ????????? ??? ?????????? ????????? ?? ???? ????????
	*/
	
	public function Boolean SetAttributeValue( Object prgCtx, DAPINODE doc, String attrCode, Dynamic newVal )
		//**Class Reference Declaration
		Object		attr = $SAPDMUTILS.AttrUtils
		//**???????????? ????????
		Boolean		result
	
		Assoc attrNames = ATTR.GetNamesByAttrCode( PrgCtx, attrCode )
		if attrNames.ok
			Assoc	attribute = ATTR.FindAttributeValue(prgCtx, doc, attrNames.CategoryName, attrNames.AttrName)
			if attribute.OK
				attribute.Value[1] = newVal
				result = ATTR.UpdateAttributeValue(prgCtx, doc, attrNames.CategoryName, attribute)
			end																
		end
		
		return result
	end

	/*
	Author: Oleg Khripko
	Purpose: ?????????? ???????? ???????? ????? ??? ?????????? ????????? (??, ??, ???)
	*/
	
	public function Assoc SetFormAttribute( Object prgCtx, DAPINODE docNode, String field, Dynamic value )
		//**Class Reference Declaration
		Object		UTILS = $SAPDMUTILS.Utils
		//**???????????? ????????
		Assoc		retVal = UTILS.GetRetVal()
		//**?????????????? ????? Web-??????? FormsWebService
		Object FormsWebService = $Service.ServiceRegistry.getItem( "FormsWebService" )
		Object FormsWebServiceTemp =( IsDefined(FormsWebService) ) ?OS.NewTemp( FormsWebService ) :undefined
		if ( isDefined( FormsWebServiceTemp ) && IsDefined( prgCtx ) )
			FormsWebServiceTemp.SetProgramSession( prgCtx )
			//**?????? ????? ???????? ??????? ??? ?????????? ?????????
			retVal = FormsWebServiceTemp.SetFormField( docNode.pId, field, value )
			OS.Delete( FormsWebServiceTemp )
		else
			retVal.errMsg = "Error initializing FormsWebService"
		end
		
		return retVal
	end

	 /*
	Author: Oleg Khripko
	Type: Public Function
	Name: FindAttributeValue
	Description: sets generated SysNumber     - for generation see preference, .GenerateSapdmSysNumberRequest, \  
	      			 for specified subtypes   - for subtypes see preference .fSapdmSysNumberGenerateSubtypes, \  
	         	   into specified DTree field - for dtree field see preference .fDTreeFieldToStoreSapdmSysNumber
	   
	Parameters:
	 prgCtx  		(Object)   - session context object  PrgSession  
	 node    		(DAPINODE) - node for which attribute value should be found
	 CategoryID		(Integer)  - The ID of category which should be on the object
	 AttributeName  (String)   - Display Name of the Attribute which value should be found
	 
	returns Assoc consisting of AttributeID, AttributeValue, Boolean Result of attribute search
	*/
	
	
	public function Boolean UpdateAttributeValue(Object prgCtx, DAPINODE node, String CategoryName, Assoc attribute )
		Boolean		result
		Assoc		AttrDataAssoc
		Frame 		AttrData
		Dynamic		attributeval, i
		
		result = false
		
		Object		llnode
		
		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		AttrDataAssoc = llnode.NodeCategoriesGet(node)
		
		if AttrDataAssoc.OK
			AttrData = AttrDataAssoc.AttrData
			Integer j = length( AttrData.fDefinitions )
			
			for i = 1 to j
				if IsFeature( AttrData.fDefinitions[i], 'DisplayName' )
				
					if CategoryName == AttrData.fDefinitions[i].DisplayName
						for attributeval in AttrData.fData[i].Values[1]
							if attributeval.ID == attribute.AttributeID
								attributeval.Values = attribute.Value
								result = true
								break
							end
						end
						break
					end
			 	end
			end
		end
		
		if result
			Assoc updateresult = llnode.NodeCategoriesUpdate( node, AttrData )
			if !updateresult.OK
				result = false
			end
		end
		
		return result
	end

end
