package KPOCUSTRT

public object UtilsRT inherits KPOCUSTRT::Root

	dynamic fAdminPrgCtx
	
	public function Record AddFieldsToRecord(Record r, List fields)
		
			List aParm
			List newFields
			//add the parm
			for aParm in fields
				if ! RecArray.IsColumn(r, aParm[1])
					newFields = {@newFields, aParm[1]}
				end
			end
			r = $LLIAPI.RecArrayPkg.AddFieldsToRecord(r, newFields)
			for aParm in fields
				r.(aParm[1]) = aParm[2]
			end
		
			return r
		end

	
	public function Assoc AddStringAsDocument( Object prgCtx, DAPINODE parentNode, String docName, String text, String mimeType = 'text/plain' )
			Assoc		rtnVal
			Assoc		result
			Boolean		ok = TRUE
			Dynamic		status
			
			Object		dbConnect = prgCtx.fDBConnect		//	CAPI session.
		
			Assoc		opts
			Assoc		createInfo
			Record		addRequest = RecArray.CreateRecord( {'textfield', 'mimetype'} )
			Object		llNode
			DAPINODE	node
			DAPINODE	inheritnode
			Assoc		err
			
			opts.InheritNode = parentNode
			
			llNode = llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTextDocument )
			status = llNode.NodeAlloc( parentNode, docName, opts, undefined )
		
			ok = $WebNode.WebNodeUtils._IsNotError( dbConnect, status, err )
		
			if ok
				node = status.node
				inheritNode = status.InheritNode
			else
				rtnVal.errMsg = err.message
			end
			
			if ok
				addRequest.textfield	= text
				addRequest.mimetype		= mimeType
				
				createInfo.AttrCacheID = 0
				createInfo.attrChanges = UNDEFINED
				createInfo.inheritNode = inheritNode
				createInfo.request = addRequest
				result = llNode.NodeCreate( node, parentNode, createInfo, addRequest )
				
				if ! result.ok
					ok = FALSE
					rtnVal = result
				end
			end
		
			if IsUndefined( rtnVal.ok )
				rtnVal.ok = ok
			end
			
			return rtnVal
		end

	
	public function String AdminHTMLOption(Assoc options, String label, String sublabel = UNDEFINED )
			String		field
			Assoc		htmlOptions
			
			String		strOptions
		
			if IsDefined( options )
				htmlOptions = options.(label)
				if IsDefined( htmlOptions ) && IsDefined( sublabel) 
					if Type( htmlOptions ) == Assoc.AssocType
						htmlOptions = htmlOptions.(subLabel)
					else
						htmlOptions = UNDEFINED
					end
				end
		
				if IsDefined( htmlOptions ) && Type( htmlOptions ) == Assoc.AssocType
					for field in Assoc.Keys( htmlOptions )
						if Type( htmlOptions.(field) ) != Assoc.AssocType
							strOptions += ' ' + field + '="' + Str.String(htmlOptions.(field)) + '"'
						end
					end
				end
			end
		
			return strOptions
		
		end

	/*html
		</pre>
		<p>Call an action command for a object or object type.
		Mainly used to call it from another action command
		</p>
		<p>Parameters:</p>
		<dl>
		<dt>parm</dt>		<dd>the parm of an action command (Input, Output)</dd>
		<dt>newParm</dt>	<dd>parameters that need to be added to the request.
								It is a list of {name,value} lists.</dd>
		<dt>delParm</dt>	<dd>Parameters that need to be removed. List of names.</dd>
		</dl>
		<p>
		<strong>Warning</strong>
		This function has proved its duty in several cases, 
		but is still not as robust and independent as it should be. Use at your own risk.
		</p>
		<pre>*/
	public function void CallActionCommand(Dynamic	parm, List newParm, List delParm = {})
			
			Dynamic		request = parm.request				//	Request object.
			Dynamic		response = parm.response			//	Response object.
			Object		prgCtx = parm.prgCtx
			DAPISESSION	dSession = prgCtx.DapiSess()		//	DAPI session handle.
			
			Integer		objType	= UNDEFINED
			Integer		objId	= UNDEFINED
			DAPINODE	node
			Object		webNode
			Assoc		result
			
			// update the parm list
			
			request = $KPOCustRT.UtilsRT.AddFieldsToRecord(request, newParm)
			
			//remove the parm
			request = $KPOCustRT.UtilsRT.DropFieldsFromRecord(request, delParm)
			
			//Get the action command
			
			// Get the objId
			if RecArray.IsColumn(request, 'objId')
				if Type(request.objId) == StringType
					objId = Str.StringToInteger(request.objId)
				else
					objId = request.objId
				end
			end
		
			// find the object type
			if RecArray.IsColumn(request, 'objType')
				if Type(request.objType) == StringType
					objType = Str.StringToInteger(request.objType)
				else
					objType = request.objType
				end
			elseif IsDefined(objId)
				node = DAPI.GetNodeById(dSession, DAPI.BY_DATAID, objId)
				objType = node.pSubType
			end
			
			//find the webnode
			result = $WebNode.WebNodes.GetValidItem( objType )
			if ( result.ok )
				webNode = result.item
			else				
				response.error.message = [WebNode_ErrMsg.InvalidObjectTypeSpecified]
			end
			
			//run the action command
			parm.request = request
			webNode.('Action-' + request.objAction)(parm)
			
		end

	
	public function Assoc CreateParm( Dynamic parm, Integer subType, List extraFields = {}, String protoTypeName = "fPrototypeCreate2" )
			Assoc		rtnval
			Dynamic		apiError
			String		errMsg
			
			Boolean		ok = TRUE
			Object		prgCtx = parm.Request.prgCtx
			String		f
			
			
			// Create the record with all the information to create a new object in Content Server
			// get the Application History webnode object
			object webNode = $WebNode.WebNodes.GetItem( subType )
			List	prototype = webNode.(PrototypeName)
			Dynamic	elem
			List	fieldList
			List	valueList
			Record	req
				
			string field
			for field in RecArray.FieldNames(parm.request)
				if field in { "CTT_ID" }
					continue
				end
				fieldList = {@fieldList, field}
				valueList = {@valueList, parm.request.(field)}
			end
		
			Integer reqLen = Length(fieldList)
			for elem in prototype
				if Type(elem) == ListType
					fieldList = List.SetAdd(fieldList, elem[1])
					if reqLen != Length(fieldList)
						reqLen += 1
						valueList = {@valueList, Undefined}		
					end
				end
			end
		
			reqLen = Length(fieldList)
			for f in extraFields
				fieldList = List.SetAdd(fieldList, f)
				if reqLen != Length(fieldList)
					reqLen += 1
					valueList = {@valueList, Undefined}		
				end
			end
		
			req = RecArray.CreateRecord(fieldList, valueList)
			parm.request = req
			
			Assoc response
			Assoc errorA
			Assoc data
			parm.response = response
			parm.response.data = data
			parm.response.error = errorA
			parm.prgCtx = prgCtx
		
			if IsUndefined( rtnval.OK )
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiError = apiError
			end
			
			return( rtnval )
		end

	
	public function Record DropFieldsFromRecord( \
			Record		r, \
			List		fields )
			
			String		fieldName
			RecArray	array = RecArray.Create( RecArray.FieldNames( r ) )
			
			
			RecArray.AddRecord( array, RecArray.GetRecord( r ) )
			
			for fieldName in fields
				RecArray.DropField( array, fieldName )
			end
			
			return( array[ 1 ] )
		end

	
	public function void ExtendNodeRec(Object prgCtx, RECARRAY contents, List AllowedSubtypes = UNDEFINED)
			RECORD rec
			String	field
			DAPINODE node
			DAPISESSION dSession = prgCtx.DapiSess()
			Object llNode
			Assoc subTypes
			Integer subType
			
			node = DAPI.GetNodeById(dSession, DAPI.BY_DATAID, contents[1].dataid)
			$LLIAPI.LLNodeSubsystem.GetItem( node.psubtype ).NodeInfo(node)
			List	fieldList =  $LLIAPI.LLNodeSubsystem.GetItem( node.psubtype ).fFieldNames
			RecArray.AddField(contents, fieldList)
				
			for rec in contents
				subtype = rec.subtype
				if IsUndefined(AllowedSubTypes) || subtype in AllowedSubtypes 
					if IsUndefined(subTypes.(subtype))
						subTypes.(subtype) = Assoc.CreateAssoc()
						subTypes.(subtype).LLnode = $LLIAPI.LLNodeSubsystem.GetItem( subtype )
						subTypes.(subtype).WebNode = $WebNode.WebNodes.GetItem( subtype )
					end
					node = DAPI.GetNodeById(dSession, DAPI.BY_DATAID, rec.dataid)
					llNode = subTypes.(subtype).LLNode
					llNode.NodeInfo(node)
					for field in fieldList
						rec.(field) = llNode.('DisplayField' + field)(prgCtx, node)
					end
				end
			end
		
		end

	script GetConnection
	
			
				//Get a CAPICONNECT object from scratch. 
				//Use this only if you can not reuse an existing one, for example via prgCtx or $PrgSession.
				function CAPICONNECT GetConnection()
				
					Assoc			retVal, value
					CAPICONNECT		conn = undefined
					Boolean			ok = TRUE
					String			errMsg = ""
					Integer			errCode = 0
					
					
					// Get one via a new prgCtx
					Assoc newPrgCtx = .GetPrgCtx()
					if newPrgCtx.OK
						return newPrgCtx.PrgCtx.dSession().fDBconnect.fConnection
					end
					
					
					// Get Content Server connection if data is undefined
					Assoc	data = GetLLConnection()
				
				
					// Massage data
					data = MassageData( data )
							
					// Get connection
					if IsDefined(data.type) && IsDefined(data.server) && IsDefined(data.database) && IsDefined(data.user) && IsDefined(data.password)
				
						if Length(data.user)	// Oracle seems to barf otherwise
							conn = CAPI.AllocConnect( data.type, data.server, data.database, data.user, data.password )
							if IsError(conn)
								ok = FALSE
								errCode = 37700001
								errMsg = "Could not establish an external database connection"
							end
						else
							ok = FALSE
							errCode = 37700004
							errMsg = "A user name must be specified"	
						end
							
					else
						ok = FALSE
						errCode = 37700002
						errMsg = "One or more parameters in the connection data are undefined"
					end			
				
					value.capiCtx = conn
					
					retVal.ok = ok
					retVal.errCode = errCode
					retVal.errMsg = errMsg
					retVal.value = value
					
				//	return( retVal )
					return conn
						
				end
				
				
				
				function Assoc GetLLConnection()
				
					Assoc		a
					String		tmpStr
					Assoc		retVal		
						
				
					tmpStr = "dbconnection:" + $kernel.SystemPreferences.GetPref( 'general', 'dftConnection' )
					
					if IsDefined( tmpStr ) && !IsError( tmpStr )
					
						a = $kernel.SystemPreferences.ListValues( tmpStr )
						
						if IsDefined( a )
						
							retVal.type = a.servtype
							retVal.database = a.database
							retVal.user = a.username
							if IsDefined(a.encodeduserpwd)
								retVal.password = Str.Decode( a.encodeduserpwd )
							else
								retVal.password = $Kernel.Cipher.DecryptNamedKey( a.encrypteduserpwd, 'data' )  // new name in LL 9.5
							end
							retVal.server = IsDefined(a.servname) ? a.servname : ""
							 		
						end
						
					end
				
					return( retVal )
				
				end
				
				function Assoc MassageData( Assoc data )
				
					if Type(data.type) == StringType
					
						switch( Str.Upper(data.type) )
						
							case 'ORACLE'
								data.type = CAPI.CT_ORACLE			
							end
							
							case 'MSSQL'
								data.type = CAPI.CT_MSDBLIB
							end
							
							case 'HANA'
								data.type = CAPI.CT_HANA
							end
		
							case 'POSTGRESQL'
								data.type = CAPI.CT_POSTGRESQL
							end
							
							default
								data.type = 0
							end
														
						end		
					
					end
				
				
					// Oracle does not require this parameter
						
					if data.type == CAPI.CT_ORACLE
						data.database = ""
					end	
				
					// Decode password
					
					if IsError( data.password )
						data.password = ""
					end
								
					return( data ) 			
				
				end
				
			
		
	
	endscript

	script LLVersion
	
			
				// The function is true if the current Content Server version is equal to the specified version.
				// Only the part that is specified is compared.
				// The specified version is in the format {Major, Minor, Maintenance, SP}, e.g. LL 9.2.0 SP1 = {'9', '2', 0, 1}. All 9.2 versions = {9, 2}.
				Function Boolean LLVersion( List version )
					List	curLLVersion
					Integer	index
					
					curLLVersion = System.AppVersionList()
					curLLVersion ={@curLLVersion[1:2], @curLLVersion[4:], System.AppPatchLevel()}
					
					for index = 1 to Length(version)
						if AsInteger(version[index]) != AsInteger(curLLVersion[index])
							return FALSE
						end
					end
					
					return TRUE
				end
				
				Function Integer AsInteger( dynamic vers )
					if Type(vers) == IntegerType
						return vers
					end
					
					if Type(vers) == StringType
						return Str.StringToInteger(vers)
					end
					
					return UNDEFINED
				end
			
		
	
	endscript

	script LLVersionAfter
	
			
				// The function is true if the current Content Server version is a later version then specified version.
				// Only the part that is specified is compared.
				// The specified version is in the format {Major, Minor, Maintenance, SP}, e.g. LL 9.2.0 SP1 = {9, 2, 0, 1}. All 9.2 versions = {9, 2}.
				Function Boolean LLVersionAfter( List version, Boolean orEqual = FALSE )
					List	curLLVersion
					Integer	index
					
					curLLVersion = System.AppVersionList()
					curLLVersion ={@curLLVersion[1:2], @curLLVersion[4:], System.AppPatchLevel()}
					
					for index = 1 to Length(version)
						if AsInteger(version[index]) < AsInteger(curLLVersion[index])
							return TRUE
						end
						if AsInteger(version[index]) > AsInteger(curLLVersion[index])
							return FALSE
						end
					end
					
					return orEqual
				end
				
				Function Integer AsInteger( dynamic vers )
					if Type(vers) == IntegerType
						return vers
					end
					
					if Type(vers) == StringType
						return Str.StringToInteger(vers)
					end
					
					return UNDEFINED
				end
			
		
	
	endscript

	script LLVersionBefore
	
			
				// The function is true if the current Content Server version is an earlier version then the specified version.
				// Only the part that is specified is compared.
				// The specified version is in the format {Major, Minor, Maintenance, SP}, e.g. LL 9.2.0 SP1 = {9, 2, 0, 1}. All 9.2 versions = {9, 2}.
				Function Boolean LLVersionAfter( List version, Boolean orEqual = FALSE )
					List	curLLVersion
					Integer	index
					
					curLLVersion = System.AppVersionList()
					curLLVersion ={@curLLVersion[1:2], @curLLVersion[4:], System.AppPatchLevel()}
					
					for index = 1 to Length(version)
						if AsInteger(version[index]) > AsInteger(curLLVersion[index])
							return TRUE
						end
						if AsInteger(version[index]) < AsInteger(curLLVersion[index])
							return FALSE
						end
					end
					
					return orEqual
				end
				
				
				Function Integer AsInteger( dynamic vers )
					if Type(vers) == IntegerType
						return vers
					end
					
					if Type(vers) == StringType
						return Str.StringToInteger(vers)
					end
					
					return UNDEFINED
				end
			
		
	
	endscript

	script NextParamString
	
			
				// Getthe next parameter string.
				// - strips leading white space
				// - recognizes quoted parameters. ' and " can be used as quote parameter.
				// - quotes are escaped by putting 2 quotes.
				function Assoc nextParam(String s)
					Assoc field
					Integer len = 1
					Integer lenStart
					String	quote
					List	whiteSpace = {' ', Str.Tab() }
					
					for ( len = 1; s[len] in whiteSpace && len <= Length( s ); len += 1 )
						// nothing
					end
					
					lenStart = len
					
					if s[len] in {"'", '"'}
						quote = s[len]
						lenStart += 1
						while len <= length(s)
							len += 1
							if s[len] == quote[1]
								len += 1
								if s[len] in whiteSpace || len > length(s)
									len -= 1
									break
								end
								if s[len] != quote[1]
									len -= 1
									echo('Error in getField: ', s)
									break
								end
							end
						end
						field.len = len
						field.value = s[lenStart:len - 1]
						if Str.Locate(field.value, quote[1] + quote[1])
							field.value = Str.ReplaceAll(field.value, quote[1] + quote[1], quote[1])
						end
					elseif len <= Length(s)
						while len <= length(s)
							if s[len] in whiteSpace
								break
							end
							len += 1
						end
						len -= 1
						field.len = len
						field.value = s[lenStart:len]
					else
						field.len = len
					end	
				
					return field
				end 
				
				/* tests
				Assoc result
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( 'hans')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( 'hans ')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( ' hans')
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"hans"')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"hans "')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '" hans"')
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"hans" ')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( ' "hans"')
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"hans" kees')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( ' "hans" kees')
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"ha""ns" ')
				result = $SiemensFollowUpExtensions.Utils.NextParamString( '"ha""""ns" ')
				
				result = $SiemensFollowUpExtensions.Utils.NextParamString( ' "hans"kees')
				
				
				result = result
				*/
			
		
	
	endscript

	
	public function Assoc ReindexNodeForSearch( Object prgCtx, Integer nodeID, Integer version, Boolean force = FALSE )
			Assoc	result
		
			if force
				result = $IndexObject.UpdateUtils.AddEvent( prgCtx, DAPI.NOTIFY_DELETE, nodeID, version )
				if ! result.ok
					return result
				end
			end
		
			result = $IndexObject.UpdateUtils.AddEvent( prgCtx, DAPI.NOTIFY_UPDATE, nodeID, version )
		
			return result
		
		end

	
	public function String ReplacePlaceHolders( Object prgCtx, String val, Assoc context = Assoc.CreateAssoc() )
			String			retVal = val
			List			findResult
			PatFind			findPattern
			
			String			functionName
			String			functionParams
			List			params
			
			Object			placeHolder
			
			if IsUndefined(val) || IsError(val)
				retVal = ''
			else
				findPattern = Pattern.CompileFind( '@<<[! 	/@<@>]+>[ 	]*<[!/@<@>]*>[ 	]+/@>' )
				
				repeat
					findResult = Pattern.Find( retVal, findPattern )
					
					if ( IsDefined( findResult ) )
						functionName = findResult[ 4 ]
						functionParams = findResult[ 5 ]
						
						// get function
						placeHolder = $KPOCustRT.PlaceHolder.GetItem( functionName )
						params = .SplitParamString( functionParams )
						
						// call function
						
						val = placeHolder.Value( prgCtx, params, context )
						
						retVal = retVal[ : findResult[ 1 ] - 1 ] + val + retVal[ findResult[ 2 ] + 1 : ]
					end
				until ( !IsDefined( findResult ) )
			end
		
		
			return retVal
		end

	/*html
		</pre>
		<p>The use of ReplaceScript is depreciated. Use WrapScripts in stead.</p>
		<p>Replace an script with a new one, keep the original code. 
		The original function is renamed, so you can call the original function from your new function.
		This function is mainly used to add some code to the beginning or end of an existing script without the need to change the original code.
		After an upgrade of Content Server it is not necessary to check if the original code has changed.</p>
		<p>Parameters:</p>
		<dl>
		<dt>Object docObject</dt>		<dd>the object the script is a feature of.</dt>
		<dt>String origScriptName</dt>	<dd>the name of the script to be replaced. The script that is replaced is docObject.(origScriptName)</dt>
		<dt>String prefix</dt>			<dd>the name of the original function is prefixed with this string.
											Typically this will be the name of your ospace. Different modules can now replace 
											the same script without influencing each other.</dt>
		<dt>String newScript</dt>		<dd>the new script code</dt>
		<dt>String funcName</dt>		<dd>the name of the original function, default origScriptName</dt>
		</dl>
		
		<p>
		<b>Example</b></p>
		<p>For extending the function <i>Execute</i> of the object </i>LLRequestHandler</i> in the ospace myOSpace, do the following: 
		
		<ol>
		<li>Create an orphan of </i>LLRequestHandler</i> in  your ospace.</li>
		<li>Create a copy of the <i>Execute</i> function and call it <i>executed patched</i>.</li>
		<li>Edit the <i>executed patched</i> function
			<ol>
				<li>Rename the execute function to <i>myOSpaceExecute</i>.</li>
				<li>To the top of the <i>execute patched</i> function add the folowing code:
					<pre>
		function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
			
			// Code you want to do before calling the original function.
			
			// Call the original function.
			myOSpaceExecute( ctxIn, ctxOut, r)
			
			// Code you want to do after calling the original function.
		
			return Undefined
		end
					</pre>
				</li>
				<li>Compile the function function to check for any errors.</li>
			</ol>
		</li>
		<li>Change the type of the original <i>execute</i> feature to string.</li>
		<li>Copy and paste the code of the new <i>Execute</i> function from <i>executed patched</i> to <i>execute</i>. 
		    Don't copy the <i>myOSpaceExecute</i> function.</li>
		<li>Add the script __init to the LLRequestHandler orphan. Run the buildOSPace function of the globals object.
		The __init function will be executed when Content Server is started.</li>
		</li>
		<li>Edit the <i>__init</i> function. Add the following code:
		<pre>
		function void __Init()
			Object superObject = OS.Parent(this)
			$KPOCustRT.UtilsRT.ReplaceScript(superObject, 'Execute', 'myOSpace', this.Execute)
		end
		</pre>
		</li>
		<li>Restart Content Server to test that it works.</li>
		</ol>
		</p>
		<pre>*/
	public function void ReplaceScript(Object docObject, String origScriptName, String prefix, String newScript, funcName = origScriptName)
		
			// Get the original script
			//--echo('ReplaceScript')
			echo('The use of ReplaceScript is depreciated. Use WrapScripts in stead. (', docObject.OSName, '.', origScriptName, ')')
			String originalScript = Compiler.Source( docObject.(origScriptName) )
			if IsUndefined(originalScript) || IsError(originalScript)
				echo(Str.Format("%1Error: Unable to get originalScript for %3: %2%1", Str.EOL(), originalScript, origScriptName))
				return
			end
			
			//If done it before, don't do it again
			If IsDefined(Str.LocateI(originalScript, prefix + funcName))
				echo(Str.Format("%1Warning: It seem that %2 is alreaded replaced.%1", Str.EOL(), origScriptName))
				return
			end
		
			Integer	startFuncPos = Str.LocateI(originalScript, 'function')
			if IsUndefined(startFuncPos) || IsError(startFuncPos)
				echo(Str.Format("%1Error: Unable to get startFuncPos for %3: %2%1", Str.EOL(), startFuncPos, origScriptName))
				return
			end
		
			Integer	startFuncNamePos = Str.LocateI(originalScript[startFuncPos:], funcName)
			if IsUndefined(startFuncNamePos) || IsError(startFuncNamePos)
				echo(Str.Format("%1Error: Unable to get startFuncNamePos for %3: %2%1", Str.EOL(), startFuncNamePos, funcName))
				return
			end
			startFuncNamePos += startFuncPos - 1
			
			//Rename the function in the old script to <prefix><funcName>
			originalScript = originalScript[:startFuncNamePos - 1] + prefix + originalScript[startFuncNamePos:]
			
			//Get the new script
			if IsUndefined(newScript) || IsError(newScript)
				echo(Str.Format("%1Error: Unable to get newScript: %2%1", Str.EOL(), newScript))
				return
			end
			
			//Combine the scripts
			string combinedScript = newScript + Str.EOL() + originalScript
			//--echo(combinedScript)
			
			//Overwrite the existing script
			docObject.(origScriptName) = Compiler.Compile(combinedScript)
			//--echo('Exit ReplaceScript')
		end

	
	public function List SetAddStrI(List theList, String name)
			string s
			for s in theList
				if (Str.Upper(s) == Str.Upper(name))
					return theList
				end
			end
			
			return { @theList, name }
		
		end

	
	public function List SplitParamString( String params )
			List		retParams
			Assoc		nextParam
			Integer		start = 1
			
			repeat 
				nextParam = .NextParamString( params[start:] )
				if IsDefined( nextParam.value )
					retParams = {@retParams, nextParam.value}
				end
				start += nextParam.len
			until IsUndefined( nextParam.value )
			
			return retParams
		
		end

	
	public function Assoc TmpFileName ( String FileTag, String fileExtension )
		
			Assoc 			retVal
			//String			directorySep
			String			fileName
			String			tempDir = $Kernel.FileUtils.GetTempDir()
			String 			fullPath
			Boolean			ok = true
			String 			markerTag
			
			//directorySep = File.Separator()
			
			markerTag = str.String( System.ThreadID() )
			
			fileName = Str.Format( '%1%2.%3', markerTag, FileTag, fileExtension )
		
			fullPath = tempDir
		
			if !File.Exists( fullPath )
				ok = File.Create( fullPath )
			end
			
			retVal.ok = ok
			retVal.value = fullPath + fileName
		
			return retVal
			
		end

	/*html
		</pre>
		<p>Replace scripts with a new one and keep the original code. Or add scipts. All the changed and added scripts will be placed on the parent object. 
		The original script is renamed, so you can call the original script from your new script.
		This function is mainly used to add some code to the beginning or end of an existing script without the need to change the original code.
		After an upgrade of Content Server it is not necessary to check if the original code has changed.</p>
		<p>Parameters:</p>
		<dl>
		<dt>Object obj</dt>				<dd>the object that contains the new scripts.</dt>
		<dt>Object parent</dt>			<dd>The object which scripts are replaced. default is the parent object.</dt>
		<dt>String suffix</dt>			<dd>The name of the original script is suffixed with this string.
											Default is _&lt;OSpaceName&gt;. Different modules can replace 
											the same script without influencing each other.</dt>
		<dt>List excludeScriptNames</dt><dd>Scripts of <b>obj</b> that will not replace parent scripts. Default is {'__init'}</dt>
		</dl>
		
		<p>
		<b>Example</b></p>
		<p>For extending the function <i>Execute</i> of the object </i>LLRequestHandler</i> in the ospace myOSpace, do the following: 
		
		<ol>
		<li>Create an orphan of </i>LLRequestHandler</i> in  your ospace.</li>
		<li>Edit the <i>executed</i> function
			<ol>
				<li>Remove the existing code.</li>
				<li>Write the following code for the <i>execute</i> function:
					<pre>
		function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
			
			// Code you want to do before calling the original function.
			
			// Call the original function.
			.Execute_myOSpace( ctxIn, ctxOut, r)
			
			// Code you want to do after calling the original function.
		
			return Undefined
		end
					</pre>
				</li>
				<li>Compile the function function to check for any errors.</li>
			</ol>
		</li>
		<li>Add the script __init to the LLRequestHandler orphan. Run the buildOSPace function of the globals object.
		The __init function will be executed when Content Server is started.</li>
		</li>
		<li>Edit the <i>__init</i> function. Add the following code:
		<pre>
		function void __Init()
			echo("Wrapping LLRequesthHanndler scripts")
			$KPOCustRT.UtilsRT.WrapScripts(this)
		end
		</pre>
		</li>
		<li>Restart Content Server to test that it works.</li>
		</ol>
		</p>
		<pre>*/
	public function WrapScripts ( \ 
			Object obj, \ 
			Object parent = OS.Parent (obj), \
			String suffix = '_' + OS.fileName(obj), \ 
			List excludeScriptNames = { '__Init', 'fEnabled' } \
		) 
			/* Original version by Chris Webster */  
		
			// no permanent changes please! 
			if not OS.ReadOnly (parent) 
			
				// 
				// Check to see if we should be allowing overwriting. This should only be the case if you are using oclipse and have the source present.
				// 
				if ( $Kernel.SystemPreferences.GetPrefBoolean( 'kpocustrt', 'WrapEvenUnlocked', FALSE ) != TRUE )
				
					echo ('Ospace ', OS.Filename (parent), ' unlocked: will not override') 
					return Undefined
				end
			end 
			
			String featureName
			
			echo('	WrapScripts of ', Str.Upper(OS.Filename (parent)), '.', parent.OSName, ':')
		
			for featureName in OS.Features (obj) 
				// ignores 
				continueif featureName in excludeScriptNames 
				
				// ignore plain inherited (we only want new and overrides) 
				continueif OS.FeatureInfo (obj, featureName)[6] == 2 
				
				// create feature if necessary 
				if not OS.IsFeature (parent, featureName) 
					OS.AddFeature (parent, featureName) 
				
				else 
					// what to name the original 
					String previousFeatureName = featureName + suffix 
				
					// overwritten already? ignore 
					if OS.IsFeature (parent, previousFeatureName)
						echo(parent.osName, '.', previousFeatureName, ': already exists. skipped')
						continue
					end
					
					// save the previous 
					OS.AddFeature (parent, previousFeatureName) 
					parent.(previousFeatureName) = parent.(featureName) 
				end 
				
				// override 
				echo('        ', featureName )
				parent.(featureName) = obj.(featureName) 
			end 
			
		end

	
	public function String XHTMLifyText( \
			String		input, \
			Boolean		blinkSafe = TRUE, \
			Boolean		cvtNL = TRUE )
			
			String		html
			String		xhtml
			
			html = $LLIAPI.FormatPkg.HTMLifyText(input, blinksafe, cvtNL)
			if cvtNL
				xhtml = Str.ReplaceAll(html, '<BR>' + Str.EOL(), '<br />')
			else
				xhtml = Str.ReplaceAll(html, Str.EOL(), '')
			end
			
			return xhtml
		end

	
	public function Assoc getPrgCtx(String userName = 'Admin')
			Assoc		   rtnval
			Assoc		   retAssoc
			
		// 2002-07-08
		//		HS		refCount mismatch error when called during an action that results in a HTML page.
		//				retAssoc.prgCtx.AllocDSession(); retAssoc.prgCtx.AllocUSession() --> retAssoc.prgCtx.DSession(); retAssoc.prgCtx.USession()
		// 2003-07-22
		//		HS		When the program context is not created don't call any if its functions.
		
			retAssoc.OK = FALSE
		#ifndef OLD
			String		cnctName = $Kernel.SystemPreferences.GetPrefGeneral( 'DftConnection' )
			
			rtnVal = $LLIApi.PrgSession.CreateNewNamed( cnctName, {userName, UNDEFINED, '' })
		
			if rtnval.OK
					retAssoc.PrgCtx = rtnVal.pSession
					retAssoc.OK = TRUE
			else
					retAssoc.OK = FALSE
					retAssoc.APIError = Str.String( rtnval.APIError )
					retAssoc.ErrMsg = [DbWizAPI_ErrMsg.UnableToCreateProgramSessionForSystemModuleSetup]
			end
		#else
		
			dbinfo = Assoc.FromRecord( $LLIApi.DbInfoPkg.Findrec( $Kernel.SystemPreferences.GetPrefGeneral( "DftConnection" ) ) )
			if (dbinfo.servname==Undefined)
					dbinfo.servname=''
			end
			cnctData.DBType=$LLIApi.DbinfoPkg.MapServerTypeFromString( dbinfo.servType)
			cnctData.DBServer=dbinfo.servname
			cnctData.DBName=dbinfo.database
			cnctData.User=dbinfo.username
			cnctData.Password=dbinfo.encodeduserpwd
		
		
			List			userInfo = { 'Admin', cnctData.fAdminUserPwd }
		
			if ( cnctData.DBType == CAPI.CT_ORACLE )
					sessionName = cnctData.User
			else
					sessionName = cnctData.DBName
			end
		
			sessionInfo = $LLIApi.DbInfoPkg.SessionListToRec( \
							sessionName, \
							{ \
									cnctData.DBType, \
									0, \
									cnctData.DBServer, \
									cnctData.DBName, \
									cnctData.User, \
									cnctData.Password, \
									'' } )
		
			if IsDefined( sessionInfo )
					rtnval = $LLIApi.PrgSession.CreateNew( \
													sessionInfo, \
													userInfo, \
													FALSE, \
													Undefined, \ // Don't use the confirm schema versions callback, 'cause we're trying to install it
													0 )
		
		
							retAssoc.PrgCtx = rtnVal.pSession
							retAssoc.OK = TRUE
					else
							retAssoc.OK = FALSE
							retAssoc.APIError = Str.String( rtnval.APIError )
							retAssoc.ErrMsg = [DbWizAPI_ErrMsg.UnableToCreateProgramSessionForSystemModuleSetup]
					end
			end
		#endif
		
		if retAssoc.OK
			retAssoc.prgCtx.DSession()
			retAssoc.prgCtx.USession()
	
			if !IsFeature(retAssoc.prgCtx, "fDSession")
					.fAdminPrgCtx = retAssoc.prgCtx
					echo ("Alloc new PrgCtx")
			end
		end
	
		return( retAssoc )
	end

	
	public function String timeInSec(Integer mSec)
		
		return Str.String( mSec )[ : -4 ] + '.' + ('0000' + Str.String( mSec ))[ -3 : ]
	end

end
