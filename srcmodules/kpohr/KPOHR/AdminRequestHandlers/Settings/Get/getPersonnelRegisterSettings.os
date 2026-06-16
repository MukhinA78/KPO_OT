package KPOHR::AdminRequestHandlers::Settings::Get

public object getPersonnelRegisterSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic	res
		assoc response = Assoc.CreateAssoc()
		response.data = Assoc.CreateAssoc()
		Object	prgCtx	= .PrgSession()
		Assoc	retVal
		
		//string Test = 'A<1,?,''AttrDocumentTypeID''=5,''AttrPersonID''=4,''BinderClassifID''=2621767,''CategoryID''=2602440,''ClassifRows''=V{<''ClassifForMapping'',''AttrContractType''><2602467,{''PC'',''EA''}>},''DefaultClassifForMapping''=2602468,''DocumentClassifID''=2624407,''EnableRenameDocumentByType''=true,''ExpatClassifID''=2602467,''LineManagerService''=''https://orgcharttst/Int/GetLineManagersByUserId/<personID>'',''NationalClassifID''=2602468,''PermRows''=V{<''Perm_Classif'',''Perm_ClassifTitle'',''Perm_DocType'',''Perm_Group'',''Perm_GroupTitle'',''Perm_Perm''><2602468,''National'',3658064,''2606258'',''HR : Reward'',36867><2602468,''National'',3658064,''2607577'',''HR : Recritment'',258191><2602468,''National'',3658064,''2607358'',''HR : Operations'',258191><2602468,''National'',3658064,''2606257'',''HR : Operations Management'',36867><2602468,''National'',2178538,''2606258'',''HR : Reward'',36867><2602468,''National'',2178538,''2607577'',''HR : Recritment'',258191><2602468,''National'',2178538,''2607358'',''HR : Operations'',258191><2602468,''National'',2178538,''2606257'',''HR : Operations Management'',36867><2602468,''National'',2178536,''2606258'',''HR : Reward'',36867><2602468,''National'',2178536,''2607577'',''HR : Recritment'',258191><2602468,''National'',2178536,''2607358'',''HR : Operations'',258191><2602468,''National'',2178536,''2606257'',''HR : Operations Management'',36867><2602468,''National'',1691,''@User'','''',36867><2602468,''National'',1691,''@LineManager'','''',36867><2602468,''National'',1691,''2607357'',''HR : Emp Com'',36867><2602468,''National'',1691,''2606258'',''HR : Reward'',36867><2602468,''National'',1691,''2607577'',''HR : Recritment'',258191><2602468,''National'',1691,''2607358'',''HR : Operations'',258191><2602468,''National'',1691,''2606257'',''HR : Operations Management'',36867><2602467,''Expat'',1507993,''@User'','''',36867><2602467,''Expat'',1507993,''@LineManager'','''',36867><2602467,''Expat'',1507993,''2607357'',''HR : Emp Com'',258191><2602467,''Expat'',1507993,''2607577'',''HR : Recritment'',36867><2602467,''Expat'',1507993,''2606257'',''HR : Operations Management'',36867><2602468,''National'',2178537,''@User'','''',36867><2602468,''National'',2178537,''@LineManager'','''',36867><2602468,''National'',2178537,''2606258'',''HR : Reward'',36867><2602468,''National'',2178537,''2607577'',''HR : Recritment'',258191><2602468,''National'',2178537,''2607358'',''HR : Operations'',258191><2602468,''National'',2178537,''2606257'',''HR : Operations Management'',36867><2602468,''National'',8570170,''@User'','''',36867><2602468,''National'',8570170,''@LineManager'','''',36867><2602468,''National'',8570170,''2606258'',''HR : Reward'',36867><2602468,''National'',8570170,''2607577'',''HR : Recritment'',258191><2602468,''National'',8570170,''2607358'',''HR : Operations'',258191><2602468,''National'',8570170,''2606257'',''HR : Operations Management'',36867><2602467,''Expat'',8570170,''@User'','''',36867><2602467,''Expat'',8570170,''@LineManager'','''',36867><2602467,''Expat'',8570170,''2607357'',''HR : Emp Com'',258191><2602467,''Expat'',8570170,''2606257'',''HR : Operations Management'',36867><2602468,''National'',3629519,''2606258'',''HR : Reward'',36867><2602468,''National'',3629519,''2607577'',''HR : Recritment'',258191><2602468,''National'',3629519,''2607358'',''HR : Operations'',258191><2602468,''National'',3629519,''2606257'',''HR : Operations Management'',36867><2602468,''National'',320784,''2606258'',''HR : Reward'',36867><2602468,''National'',320784,''2607577'',''HR : Recritment'',258191><2602468,''National'',320784,''2607358'',''HR : Operations'',258191><2602468,''National'',320784,''2606257'',''HR : Operations Management'',36867><2602468,''National'',2178535,''2606258'',''HR : Reward'',36867><2602468,''National'',2178535,''2607577'',''HR : Recritment'',258191><2602468,''National'',2178535,''2607358'',''HR : Operations'',258191><2602468,''National'',2178535,''2606257'',''HR : Operations Management'',36867><2602468,''National'',1731,''2606258'',''HR : Reward'',36867><2602468,''National'',1731,''2607577'',''HR : Recritment'',258191><2602468,''National'',1731,''2607358'',''HR : Operations'',258191><2602468,''National'',1731,''2606257'',''HR : Operations Management'',36867><2602468,''National'',42699,''2606258'',''HR : Reward'',36867><2602468,''National'',42699,''2607577'',''HR : Recritment'',258191><2602468,''National'',42699,''2607358'',''HR : Operations'',258191><2602468,''National'',42699,''2606257'',''HR : Operations Management'',36867><2602468,''National'',6288476,''2607357'',''HR : Emp Com'',258191><2602468,''National'',6288476,''2606367'',''HR : Cost Control'',36867><2602468,''National'',6288476,''2606257'',''HR : Operations Management'',36867><2602468,''National'',8925360,''2607357'',''HR : Emp Com'',258191><2602468,''National'',8925360,''2606367'',''HR : Cost Control'',36867><2602468,''National'',8925360,''2606257'',''HR : Operations Management'',36867><2602468,''National'',302208,''2607577'',''HR : Recritment'',258191><2602468,''National'',302208,''2607358'',''HR : Operations'',258191><2602468,''National'',302208,''1998642'',''HR'',36867><2602467,''Expat'',302208,''2607357'',''HR : Emp Com'',258191><2602467,''Expat'',302208,''1998642'',''HR'',36867><2602468,''National'',99999999,''2607577'',''HR : Recritment'',258191><2602468,''National'',99999999,''2607358'',''HR : Operations'',258191><2602468,''National'',99999999,''2606257'',''HR : Operations Management'',36867><2602467,''Expat'',99999999,''2607357'',''HR : Emp Com'',258191><2602467,''Expat'',99999999,''2606257'',''HR : Operations Management'',36867>},''PersonsClassifID''=2622427,''RenamedtemplatesRows''=V{<''RenameDocumentType'',''RenameValueTemplate''><''Employee Binder'',''{Person.Attr_FullName} ({Person.Attr_EmployeeNumber})''><''CV_EXP'',''{Person.Attr_FullName} || {Document Type.Attr_Type} || {Issue Date??Current Date}''><''Diploma'',''{Person.Attr_FullName} || {Document Type.Attr_Type} || {Issue Date??Current Date}''><''Job Description Signed'',''{Person.Attr_FullName} || {Document Type.Attr_Type} || {Issue Date??Current Date}''><''Work Permission'',''{Person.Attr_FullName} || {Document Type.Attr_Type} || {Issue Date??Current Date}''>},''UserService''=''https://orgcharttst/Int/GetUserById/<personID>'',''UserServiceAcountLogin''=''KIOAKSAI\\OrgChartService'',''UserServiceAcountPassword''=''CQ$9%QNg''>'
		//Dynamic testData = Str.StringToValue( Test )
		
		res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
		
		Assoc pmr = $KPOHR.Utils.getPermissionsMappingRules( prgCtx )
		RecArray PermissionsMapping
		if( pmr.ok && Length( pmr.data ) > 0 )
			PermissionsMapping = pmr.data
		end
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings"
			return retVal
		end
		if IsDefined(res)
			response.data = res 
			res.PermRows = 	PermissionsMapping
		end
		
		//add document types
		res = $KPOHR.Utils.GetDocumentTypes(prgCtx)
		if !res.ok
			retVal.ok = false
			retVal.errMsg = "Cannot read Document Types from DB"
			return retVal
		end
		response.data.DocTypes = res.value
		//add "Another" option
		RecArray.AddRecord(response.data.DocTypes, {99999999, '** Another **', '** Another **', 0, 0})
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( response ) )
	end
end
