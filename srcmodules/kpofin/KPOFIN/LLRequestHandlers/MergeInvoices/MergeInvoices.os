package KPOFIN::LLRequestHandlers::MergeInvoices

public object MergeInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "MergeInvoices/index.html"
				Dynamic fRequest
				Dynamic fData
	override	List fPrototype =\
				{\
					{ "Source", IntegerType, "Source", TRUE, Undefined },\
					{ "Target", IntegerType, "Target", TRUE, Undefined },\
					{ "attrs", ListType, "Target", TRUE, Undefined }\
				}
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			Object		prgCtx	= .PrgSession()
			
			Assoc res
			.fData = assoc{}
			.fData.source_compaund = Assoc{ "ID" : Undefined, "name" : "", "type" : "Source" }
			.fData.target_compaund = Assoc{ "ID" : Undefined, "name" : "", "type" : "Target" }
			list attrs= {}
			if( isDefined( r.attrs ) )
				attrs = r.attrs
			end
			DAPINODE node
			if IsDefined(.fArgs.Source)
				node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.Source )
				if IsError(node)
					.fData.source_compaund.name = Str.String(node)
				else
					.fData.source_compaund.ID = node.pID
					.fData.source_compaund.name = node.pName
					.fData.source_compaund.documents = .getDocuments(prgCtx, node.pID)
					
					res = .getAttrs(prgCtx, node.pID, attrs )
					if res.ok
						.fData.source_compaund.attrs = res.value
					end
					
				end
			end
			
			if IsDefined(.fArgs.Target)
				node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.Target )
				if IsError(node)
					.fData.target_compaund.name = Str.String(node)
				else
					.fData.target_compaund.ID = node.pID
					.fData.target_compaund.name = node.pName
					.fData.target_compaund.documents = .getDocuments(prgCtx, node.pID)
					res = .getAttrs(prgCtx, node.pID, attrs)
					if res.ok
						.fData.target_compaund.attrs = res.value
					end
				end
			end
			
			.fRequest = r
			return Undefined
	end
	
	function RecArray getDocuments( object prgCtx, Integer id )
		//Get documents
		List documents = $SSCOMMON.Utils.GetListAllSubNodes( prgCtx, id )
		Dynamic document
		Object	webNodes = $WebNode.WebNodes
		Object  webNode
		RecArray retDocs = RecArray.Create( { "ID", "Name", "Type", "Modified", "Ordering" } )
		for document in  documents
			webNode = webNodes.GetItem( document.pSUBTYPE )
			String pic = webNode.IMG( $WEBNODE.WebnodeUtils.NodeToWebNode( document ) )
			RecArray.AddRecord(retDocs, {document.pID, \
										document.pNAME, \
										pic, \
										Date.DateToString( document.pMODIFYDATE, "%d/%m/%Y %H:%M" ), \
										document.pORDERING } )
		end
		RecArray.Sort( retDocs, { 'Ordering' } )
		return retDocs
	end
	
	function Assoc getAttrs(object prgCtx, Integer id, list availableAttrs)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "value":Undefined}
		RecArray retAttrs = RecArray.Create({"key", "value"})
		Assoc res
		res = $KPOFIN.Utils.getSettings( prgCtx )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings 'kpofin'"
			return retVal
		end
		Assoc settings = Assoc.Copy(res)
		DAPINODE compaund = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, id)
		if IsError( compaund )
			retVal.ok = false
			retVal.errMsg = [LLAPI_LLNodeErr.CouldNotRetrieveTheParentItem] + " " + Str.String(id)
			return retVal
		end	
		
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, compaund, TRUE )
		if !res.OK
			retVal.ok = false
			retVal.errMsg = [KPOFIN_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
			return retVal
		end
		Object AttrData = res.AttrData
		Assoc Attrs = $SSCOMMON.Utils.GetAttrDefAndValues(AttrData, settings.FinanceInvoicesCategoryID	)
		
		dynamic i_attr
		for i_attr in assoc.keys( Attrs )
			if( i_attr in availableAttrs )
				Integer attrID = Attrs.( i_attr ).ID
				res = .getFormattedValue(Attrs.(attrID), Attrs.(attrID).values)
				if res.ok
					RecArray.AddRecord(retAttrs, {Attrs.(attrID).DisplayName, res.value})
				end
			end
		end
		
		retVal.value = retAttrs
		return retVal
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'img/compare_and_merge.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOFIN.MergeInvoices] )
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( [KPOFIN.MergeInvoices] )
		pageManager.SetContentComponents( { livelink } )
	end
	
	function Assoc getFormattedValue(Assoc attrDef, Dynamic attrValue)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String stmt
		
		if attrDef.Type == 632 // StringKeyPopUp 
			//because we can use null keys (aaaaaa!!!)
			//go 
		elseif IsUndefined(attrValue) or Length(attrValue) == 0 or attrValue == '' or IsUndefined(attrValue[1])
			retVal.value = ''
			return retVal
		end
		
		if Type(attrValue) != ListType
			attrValue = {attrValue}
		end
		Dynamic attrValueItem
		Integer i = 1
		String formatedValue = ""
		for attrValueItem in attrValue
			switch attrDef.Type
				case 620  //m_dictionary
					integer attrVal = attrValueItem
					string _value = $KPOINTEGRATIONS.Utils.getMdictStrVal( prgCtx, attrDef, attrVal )
					if i == 1
						formatedValue = _value
					else
						formatedValue += ", " + _value
					end
				end
				case 600 //dictionary
					
					Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetAttrDisplayValue )
					Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":attrDef.DictionaryID,
																"DictionaryTableName":attrDef.DictionaryTableName,
																"CurrentPrimaryKey":attrDef.CurrentPrimaryKey,
																"RecordID":attrValueItem})
					res = rh.Execute(Undefined, Undefined, newRequest)
					res = Web.FromJSON(res.JSONStr)
					OS.Delete(rh)
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
					end
					if i == 1
						formatedValue = res.value
					else
						formatedValue += ", " + res.value
					end
				end
				case 10058, 630, 13, -7 // Date Attribute
					//retVal.value = Date.DateToString( attrValue, "%d/%m/%Y" )
					//we render correct format on client
					if i == 1
						formatedValue = Date.DateToString( attrValueItem, "%d/%m/%Y" )
					else
						formatedValue += ", " + Date.DateToString( attrValueItem, "%d/%m/%Y" )
					end
				end
				case 641 //Linked documents
					
					stmt = "select Name, SubType from DTreeCore where DataID =" + Str.String(attrValueItem)
					res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
					
					if !res.ok
						retVal.ok = false
						retVal.errMsg = res.errMsg
						return RetVal
					end
					if Length(res.data) == 0
						retVal.ok = false
						retVal.errMsg = "Cant find Name of document link"
						return RetVal
					end
					String href
					if res.data[1].subType == 749 //email
							href = "/otcs/cs.exe?func=ll&objaction=viewheader&objid=" + Str.String(attrValueItem)
					else //144
							href = "/otcs/cs.exe?func=ll&objaction=overview&objid=" + Str.String(attrValueItem)
					end
					
					if i == 1
						formatedValue = "<a target='_blank' href='" + href + "'>(" + Str.String(attrValueItem) + ") " + res.data[1].Name + "</a>"
					else
						formatedValue += ", <br/><a target='_blank' href='" + href + "'>(" + Str.String(attrValueItem) + ") " + res.data[1].Name + "</a>"
					end
				end
				case 632 // StringKeyPopUp
					Dynamic	attrRecords = Web.FromJSON( Str.Trim( attrDef.attrRecordsData ) )
					Dynamic rec
					for rec in attrRecords
						if rec.key == attrValue[1]
							formatedValue = rec.value
							break
						end
					end
				end
				default
					if i == 1
						formatedValue = Str.String(attrValueItem)
					else
						formatedValue += ", " + Str.String(attrValueItem)
					end
				end
			end
			i += 1
		end
		retVal.value = formatedValue
		return retVal
	end
end
