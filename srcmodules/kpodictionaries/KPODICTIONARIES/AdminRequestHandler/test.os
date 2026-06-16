package KPODICTIONARIES::AdminRequestHandler

public object test inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'test.html'
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object		prgCtx	= .PrgSession()
		//Dynamic		t		= $RESTAPI.RestAPIUtils.GetResponseCookie(this, 'LLCookie', true)
		String		token = ""
		Object		preferences = $Kernel.SystemPreferences
		
		string		applicationID = "", sessionCacheID = ""
		Integer		originalUser = undefined
		
		Dynamic userInfo = UAPI.GetUserByID(prgCtx.USession().fSession, 1000)
		token += Str.ValueToString(1000) //UserID
		
		// The second value is always applicationID.
		token += "/"
		
		if (IsDefined(applicationID))
			token += applicationID
		end
		
		// The third value is always sessionCacheID.
		token += "/"
		
		if (IsDefined(sessionCacheID))
			token += sessionCacheID	
		end
		
		// Add original user field for impersonating.
		token += "/"
		
		if (IsDefined(originalUser))
			token += Str.ValueToString(originalUser)
		end
		
		if (preferences.GetPrefBoolean('security', 'cookieUserPWD', false))
			token += "/" + Str.Encode(userInfo.UserPWD)
		end
		
		if (preferences.GetPrefBoolean('security', 'cookieOwnerID', false))
			token += "/" + Str.ValueToString(userInfo.OwnerID)
		end
		
		if (preferences.GetPrefBoolean('security', 'cookiePWDExpireDate', false))
			token += "/" + Str.Encode(Str.ValueToString(userInfo.PWDExpireDate))
		end
		/*	
		if (preferences.GetPrefInteger('security', 'cookieClientIPAddress', 0) != 8)
			token += "/" +  remoteAddr
		end
				
		if (preferences.GetPrefInteger('security', 'cookieExpirationMode', 1) in {1, 2})
			token += "/" + Date.DateToString(now, "%m%d%H%M%S%Y")
		end
		
		if (encrypt)
			value = $Kernel.Cipher.EncryptNamedKey('/' + token, 'cookie')
		end
			
		retval = Web.Escape(value)
		*/
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1("")
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)	
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({ guiComponents.livelink })
		pageManager.SetTitleString("")
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end