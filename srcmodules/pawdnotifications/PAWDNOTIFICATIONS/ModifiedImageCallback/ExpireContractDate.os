package PAWDNOTIFICATIONS::ModifiedImageCallback

public object ExpireContractDate inherits WEBNODE::ModifiedImageCallback::GenericModifiedImageCallback

	override	Dynamic	fALT = "The Contract expires"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFilename = ''
	override	String	fIMG = ''
	public		String  fTitle
	/*protected abstract*/
	override function Boolean _Enabled( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
		//we rewrite the features for each call, because this object is static
		.fFilename = "img/yellowflag.png"
		.fIMG = '<IMG SRC="%1" ALT="%2" title="%3" WIDTH="12" HEIGHT="12" BORDER="0" style="margin-left:5px;">'
		.fTitle = [PAWD_NOTIFICATIONS.TheContractExpiresOn]
		
		return .fEnabled
	end
	
	/*public*/
	override function String Execute( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
		String	img
		Dynamic res
		integer agentId = $PAWDNOTIFICATIONS.agentExpireContracts.fAgentID
		if ( ._Enabled( prgCtx, request, node ) )
			
			res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'ExtendetAgentsData')
			 
			if IsUndefined( res ) or IsError( res ) or ! (	isFeature( res, agentId ) \
															&& isFeature( res.(agentId),'attrDefData' ) \
															&& isFeature( res.(agentId).attrDefData,'expireDate' ) \
															&& isFeature( res.(agentId).attrDefData,'closedFlag' ) )
				return '<span style="color:red;">ExpireContracts: Cannot read settings</span>'
			end

			Assoc settings = Assoc.Copy(res)
			
			res = $PAWDATTRIBUTES.Utils.getAttrValue(prgCtx, node.DataID, settings.(agentId).attrDefData.expireDate.category, settings.(9023).attrDefData.expireDate.attribute )
			List	alertsData = settings.( agentId ).alertsData
			
			if !res.ok
				return '<span style="color:red;">ExpireContracts: Cannot read attrValue</span>'
			end
			if Length(res.value) == 0
				return ''
			end
			Dynamic expDate = res.value[1] 
			
			res = $PAWDATTRIBUTES.Utils.getAttrValue(prgCtx, node.DataID, settings.(agentId).attrDefData.closedFlag.category, settings.(9023).attrDefData.closedFlag.attribute )
			if !res.ok
				return '<span style="color:red;">Close flag: Cannot read attrValue</span>'
			end
			if Length(res.value) == 0
				return ''
			end
			
			Dynamic closeFlag = res.value[1] 
			
			if( closeFlag  )
				.fFilename = settings.(agentId).closeContractFlag
				.fTitle = "The contract closed"
			else
				if Type(expDate) != DateType 
					//return '<span style="color:red;">ExpireContracts: attribute is not a date type</span>'
					return ''
				end
				Date	now = Date.Now() 
				integer i, len = length( alertsData )
				
				if expDate < (Date.Now() - 60*60*24) //already in the past
					.fFilename = settings.(agentId).alreadyPassedFlag
				else
					boolean iconChange = false
					for( i = 1; i <=len; i+=1 )
						integer countMonths = alertsData[ i ].alertTime 
						if (expDate - now <  60*60*24*30*countMonths )
							.fFilename = alertsData[ i ].flagImg
							iconChange = true
							break
						end
					end
					if( !iconChange )
						return ''
					end
				end
				.fTitle = Str.Format( .fTitle, Date.DateToString(expDate, '%d.%m.%Y'))
			end
			
			img = ._IMG( prgCtx, request, node )
		end
		return img
	end

	/*public static*/
	override function Assoc Registration()
		Assoc	a
		// TRUE 	- for include types
		// FALSE 	- for exclude, FALSE + {} means this callback will be registered fo all types
		a.include = TRUE 
		a.applTypes = {848}
		a.nodetypes = {848}
		
		return a
	end

	/*protected*/
	override function String _IMG( \
		Object	prgCtx, \
		Record	request, \
		Record	nodeRec )
		
		return Str.Format(	.fIMG, \
							.fFilename, \
							//._URL( prgCtx, request, nodeRec ), \
							._ALT( prgCtx, request, nodeRec ), \
							.fTitle )
	end
end
