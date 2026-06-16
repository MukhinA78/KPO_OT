package KPOJOC::Utils

public object WFUtils inherits KPOJOC::KpojocRoot
	
	function assoc GetWorkPackages( object performerPrgCtx, integer workid, integer subworkid, integer taskid )
		assoc taskInfo = $WFMain.WAPIPkg.LoadTaskInfo(  performerPrgCtx, workID, subWorkID, taskID )
		if( !taskInfo.ok )
			return taskInfo
		end
		dynamic work = performerPrgCtx.WSession().AllocWork()
		if ( IsError( work ) )
			return assoc{"ok":false,"errMsg": Error.ErrorToString( work ) }
		end	
		
		dynamic status = WAPI.AccessWork( work, WorkID, SubWorkID )
		if ( IsError( status ) )
			return assoc{"ok":false,"errMsg": Error.ErrorToString( status ) }
		end
		dynamic packages = $WFMain.WAPIPkg.GetWorkPackages( perFormerPrgCtx, work, taskInfo.taskInfo )
		if ( IsError( packages ) )
			return assoc{"ok":false,"errMsg": Error.ErrorToString( packages ) }
		end
		return assoc{"ok":true, "data": packages }
	end
	
	function List GetCC(Dynamic packages)
		List cc = {}
		String ccRaw = Undefined
		dynamic pakage, values, child
		boolean attrsPacckageIsFind = false
		integer i =1
		for ( i = 1; i<=Length( packages ); i+=1 )
			pakage = packages[ i ]
			Object dataType = $WFMain.WFPackageSubsystem.GetItem( { pakage.TYPE, pakage.SUBTYPE } )
			if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
				attrsPacckageIsFind = true
				break
			end 
		end
		if( attrsPacckageIsFind )
			dynamic uData = pakage.USERDATA
			values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
			for child in uData.Content.RootSet.Children
				if ( child.Type == 11 && child.Name == "CC" )
					ccRaw = values.( child.ID ).Values[1]
					break
				end
			end
		end
		if IsDefined(ccRaw)
			// input format may be: "Blom, Edwin <BlomE@kpo.kz>; Voropaev, Mikhail <voropm@kpo.kz>; ..."
			List splitBySemicolon = Str.Elements(Str.Trim(ccRaw), ';')
			String dirtyEmail
			for dirtyEmail in splitBySemicolon
				if Length(dirtyEmail) < 3 // too short for email
					continue
				end
				// found email between < >
				List openDelim = Str.Elements(Str.Trim(dirtyEmail), '<')
				if Length(openDelim) < 2
					continue
				end
				List closeDelim = Str.Elements(Str.Trim(openDelim[2]), '>')
				if Length(closeDelim) < 2
					continue
				end
				String email = closeDelim[1]
				if IsUndefined(Str.Locate(email, '@')) //just simple check
					continue
				end
				cc = {@cc, email}
			end
		end
		return cc
	end
	
end
