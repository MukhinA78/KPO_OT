package PAWDATTRIBUTES::LLRequestHandlers

public object mailContract inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }
	}
	override	String	fHTMLFile = 'mailContract/mailContract.html'
	public		Dynamic	fEmailTemplateData;
	public		Boolean	fGo = true
	public		String	fErrorMessage = "Undefined error"
	public		Dynamic	fValueAttributeDistributionGroups
	public		Dynamic	fValueAttributeDocuments
	public		Integer	fObjID
	public		String	fNextUrl
	public		Boolean	fIsTest
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		List		catList
		Dynamic		webNode, llNode, nodeData, attrData, defineDocCategories, c, settings,
					cat, attr, valueAttributeDistributionGroups, valueAttributeDocuments, 
					node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objID )
					
		.fObjID = r.objID
		.fNextUrl = r.NextUrl
		if( IsNotError( node ) )
			webNode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webNode ) )
				llNode = WebNode.LLNode();
				if( IsError( llNode ) )
					.fGo = false;
					.fErrorMessage = "Can not get llnode by objID = " + Str.String( node.pID )
				end
			else
				.fGo = false;
				.fErrorMessage = "Can not get webnode by objID = " + Str.String( node.pID )
			end
		else
			.fGo = false;
			.fErrorMessage = "Can not get node by objID = " + Str.String( r.objID )
		end
		
		if( .fGo )
			nodeData = llnode.NodeCategoriesGet( node );
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] );
				end
			else
				.fGo = false;
				.fErrorMessage = "Can not get attrs data for object objID = " + Str.String( node.pID )
		 	end
		end
		
		if( .fGo )
			settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
			if( settings && IsNotError( settings ) )
				if( settings.CategoryProcurementContractsProfile && settings.AttributeDistributionGroups && settings.AttributeDocuments  )
					for cat in defineDocCategories
						for attr in attrData.fData.( cat ).values[1]
							if( cat[1] == settings.CategoryProcurementContractsProfile )
								if( attr.ID == settings.AttributeDistributionGroups )
									valueAttributeDistributionGroups = attrData.fData.( cat ).values[1].( attr.ID ).Values;
								end
								if( attr.ID == settings.AttributeDocuments )
									valueAttributeDocuments = attrData.fData.( cat ).values[1].( attr.ID ).Values;
								end
							end	
						end
					end
					if!( valueAttributeDocuments && valueAttributeDocuments[1] ) || !( valueAttributeDistributionGroups && valueAttributeDistributionGroups[1] )
						.fGo = false;
						.fErrorMessage = [PAWDATTRIBUTES_HTML_LABEL.AttrDGOrDocNoFill]
					end
				else
					.fGo = false;
					.fErrorMessage = "Not fill required settings"
				end
			else
				.fGo = false;
				.fErrorMessage = "Can not read Procurment contract profile settings"
			end
		end
		
		if( .fGo )
			.fIsTest = settings.isTest
			if( valueAttributeDistributionGroups && valueAttributeDocuments )
				.fValueAttributeDistributionGroups = valueAttributeDistributionGroups
				.fValueAttributeDocuments = valueAttributeDocuments
			end
			if( $ssemailsupport )
				String query = 	"select ID, TemplateID, Name, Subject, Message  from SSEmailTemplates where [TemplateID] = N'" + settings.emailTemplateID + "' order by Name asc";			
				Dynamic t = $SSCommon.Utils.execSQL(prgCtx, this, query);
				.fEmailTemplateData = t
			else
				.fGo = false;
				.fErrorMessage = "Not Install module ( ssemailsupport )"
			end
		end
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.MailContractXLATEMsg] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.MailContractXLATEMsg] )
		//guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end