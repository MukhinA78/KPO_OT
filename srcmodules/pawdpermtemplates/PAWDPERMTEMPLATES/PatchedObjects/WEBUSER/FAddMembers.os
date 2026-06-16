package PAWDPERMTEMPLATES::PatchedObjects::WEBUSER

public object FAddMembers inherits WEBUSER::UserRequestHandler::EditGroup::FAddMembers	//PAWDPERMTEMPLATES::PatchedObjects::Patch

	//override	Boolean	fEnabled = true
	
	//private object FAddMembers = WEBUSER::UserRequestHandler::EditGroup::FAddMembers
	
	override script UGActionCB
		function UGActionCB( Record u )
			
			String		retVal
			
			String template = '<LABEL FOR="%1"></LABEL><INPUT TYPE="CHECKBOX" ID="%2" NAME="%3" VALUE="%4" ONCHANGE="markDirty()"><FONT FACE="%5" SIZE="2">%6</FONT>'
			template += '<div style="float: right;"><span style="padding-left:35px;">Exclusion date: </span>'
			
			//we compile datefield.html file in oscript like weblingo:
			//;;call <.htmlPrefix() + "datefield.html">( "Exclusion_date", Date.Now(), FALSE, TRUE )'
			//write compiled html to temp directory, then read it as string
			
			String tempFile = "c:\OPENTEXT\temp\datepicker" + Str.String(Math.Random(10000)) + ".tmp"
			Dynamic result
			if( File.Create(tempFile))
				
				.fHTMLData.OSCreateDate = date.now()
				.fHTMLData.OSModDate = undefined
				result = $WebLingo.WebScript.RunFileWithArglist( .htmlPrefix() + "datefield.html",
											 					 tempFile, 
																 .fHTMLData, 
																 {"Exclusion_date_" + Str.String(u.ID), 
																 Undefined, 
																 FALSE, 
																 TRUE}, 
																 TRUE )
				if ( isUndefined( result ) || IsError( result ) )
					File fr = File.Open( tempFile, File.ReadMode )
					String  s = ""
					if ( !IsError( fr ) )
						for ( s = File.Read( fr ); \
							  s != File.E_Eof; \
							  s = File.Read( fr ) )
							//Echo( s )
							template += s + Str.EOL()
						end
						
						File.Close( fr )
						File.Delete( fr )
					end
				end
			end	
			template += "</div>"
			
			retVal = Str.Format(
						template,
						u.ID,
						u.ID,
						'addUserID',
						u.ID,
						[WebDsp_Font.SansSerif],
						[WebUser_HTMLLabel.AddToGroup] )
			
			return retVal
			
		end
	endscript
	
	override script ModHTMLPrefix
		function String ModHTMLPrefix( String moduleName = Undefined )
			
			moduleName = "webuser" //we want use original html path
			return .Module( moduleName ).HTMLPrefix()
	
		end
	endscript
	
/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .FAddMembers, 'UGActionCB', .UGActionCB )
		.WrapScript( .FAddMembers, 'ModHTMLPrefix', .ModHTMLPrefix )
		
		return _new
	end
	*/

end

