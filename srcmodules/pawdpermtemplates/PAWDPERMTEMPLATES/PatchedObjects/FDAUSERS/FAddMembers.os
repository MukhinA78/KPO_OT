package PAWDPERMTEMPLATES::PatchedObjects::FDAUSERS

public Object FAddMembers inherits FDAUSERS::FAddMembers

	override function UGActionCB( Record u )
		
		String  retVal
		
		Boolean add = TRUE
		Object  prgCtx = .fPrgCtx
		Object  pref = $Kernel.SystemPreferences
		Boolean sysAdminSignEnabled = ( pref.GetPref( 'esign', 'SysAdminSign' ) == 'true' )
		
		if ( .fGroup.Type == $Fdausers.AuthorizedGroupTypeID )
			
			if ( ( u.USERPRIVILEGES & UAPI.PRIV_PERM_SYSTEM ) != 0 ) || \
					( $Fdausers.UserUtils.IsAuthorityAdmin( prgCtx.USession(), u.ID ).AuthorityAdmin )
				
				add = FALSE
			elseif ( ( ( u.USERPRIVILEGES & UAPI.PRIV_PERM_BYPASS ) == UAPI.PRIV_PERM_BYPASS ) &&
					!sysAdminSignEnabled )
				
				add = FALSE
			end
		end
		
		if ( add )
			String template = '<INPUT TYPE="CHECKBOX" NAME="%1" VALUE="%2" ONCHANGE="markDirty()"><FONT FACE="%3" SIZE="2">%4</FONT>'
			template = Str.Format(
						template,\
						'addUserID',\	// do not xlate
						u.ID,\
						[WebDsp_Font.SansSerif],\
						[WebUser_HTMLLabel.AddToGroup] )
			template += '<div style="float: right;"><span style="padding-left:35px;">Exclusion date: </span>'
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
			
			retVal = template
		end
		
		return retVal
	end
end
