package KPOWFEXTENTION::PatchedObjects::WEBWORK

public Object ViewStep inherits WEBWORK::WorkNodeCmds::ViewStep

	/**
	 * Returns the WebNodeCmd's URL (url) targeting the specified
	 * node (node).
	 *
	 * @param {Record} args 
	 * @param {Dynamic} node 
	 * @param {String} nextURL    (optional)
	 *
	 * @return String 
	 */
	override function String URL(
		Record		args, //	RequestHandler.fArgs.
		Dynamic		node, //	WebNodes view row.
		String		nextURL		= Undefined )	//	URL to redirect to.

		String		url

		if (node.SUBTYPE == 153 && node.MAPTASK_TYPE == 50001 && node.MAPTASK_SUBTYPE == 50001)
			String s = .getURLKPOCustomViewStep(args, node, nextURL)
			if (s != "")
				return s
			end
		end
		url = .URL_bravawf( args, node, nextURL )

		if ( Str.LocateI( url, "func=brava" ) >= 0 && 
				Str.LocateI( url, "&OpenInNewWin=" ) > 0 )

			url = Str.Format( "javascript:popup_callback( escape( '%1' ), '');", url )

		end

		return url

	end
	
	function String getURLKPOCustomViewStep(Record args, Dynamic node, String nextURL = Undefined)
		
		Object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		String sqlTemplate = "select m.Map_MapObjID from WSubWork sw inner join WMap m on m.Map_MapID = sw.SubWork_MapID where sw.SubWork_SubWorkID = %1"
		String sqlQuery = Str.Format(sqlTemplate, node.WORK_WORKID)
		Assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlQuery, false)
		if( !res.ok || length(res.data)<=0)
			return ""
		end
		String urlParam = ""
		Integer mapId = res.data[1].Map_MapObjID
		Assoc mapData = $WebWFP.WFPkg.LoadMap(prgCtx, mapId)
		Object x = $WebWFP.WFTaskSubsystem.GetItem({50001, 50001})
		if !(isDefined(x) && isFeature(x,"GetMapData"))
			return ""
		end
		Assoc retMapDataVal = x.GetMapData( prgCtx, mapID, node.SUBWORKTASK_TASKID + 1, mapData.MapInfo, args )
		Integer i = 1;
		Assoc data = retMapDataVal.Data
		Assoc tabInfo = data.tabInfo
		List paneList = tabInfo.paneList 
		for (i = 1; i<=Length(paneList); i+=1)
			Assoc panel = paneList[i]
			if (isDefined(panel) && isFeature(panel, "Data") \
				&& isDefined(panel.Data) \
				&& isFeature(panel.Data, "TaskInfo") && panel.Data.TaskInfo.Type == 50001)
				
				urlParam = panel.Data.TaskInfo.exAtts.TaskUrlAddress
				break
			end
		end
		
		if (urlParam == "")
			return ""
		end
		
		if ( IsError( nextURL ) )

			nextURL = Undefined

		end
		return str.format("/otcs/cs.exe?func=%1&workid=%2&SubWorkID=%3&TaskID=%4&paneindex=0&nexturl=%5",
			urlParam,
			node.WORK_WORKID,
			node.SUBWORK_SUBWORKID,
			node.SUBWORKTASK_TASKID,
			nextURL
		)
	end
	
	override Script URL_bravawf
		
		function String URL(\
			Record		args,\										//	RequestHandler.fArgs.
			Dynamic		node,\										//	WebNodes view row.
			String		nextURL		= Undefined )								//	URL to redirect to.

			String      url = args.SCRIPT_NAME
			Integer     originIndex = -1
			Integer     attachmentsView = 0


			if ( node.OPENINSMARTUI )

				String  smartViewUrl = "/app/processes/%1/%2/%3?reload_classic_ui=true"


				if ( IsFeature( args, "func" ) && IsDefined ( args.func ) )

					if ( Str.Lower( args.func ) == 'personal.assignments' )

						//sending the index as 0 if the workflow assignment is clicked from personal -> assigment
						originIndex = 0
						smartViewUrl += Str.Format( "&origin_index=%1", originIndex )

					elseif ( Str.Lower( args.func ) == 'work.workflows' )

						//sendign the index as 1 if the workflow assignment is clicked from personal ->workflow -> assignment
						originIndex = 1
						smartViewUrl += Str.Format( "&origin_index=%1", originIndex )

					end

				end

				if ( IsFeature( node, "SmartViewAttachmentsView" ) && node.SmartViewAttachmentsView == TRUE )

					attachmentsView = 1
					smartViewUrl += Str.Format( "&attachmentsview=%1", attachmentsView )

				end

				url += Str.Format(
						smartViewUrl,
						node.WORK_WORKID,
						node.SUBWORK_SUBWORKID,
						node.SUBWORKTASK_TASKID )

			else

				String  pathInfo = ._PathInfo( args, node )	//	The URL's path info.
				String  queryString = ._QueryString( args, node )	//	The URL's query string.


				//	Do not use nexURL in an error state, let it recalculate below	

				if ( IsError( nextURL ) )

					nextURL = Undefined

				end

				//	Include path info?

				if ( IsDefined( pathInfo ) )

					url += "/" + pathInfo

				end

				//	Include query string?

				if ( IsDefined( queryString ) )

					url += "?" + queryString

					// If the viewType is present and valid, include it

					if ( IsFeature( args, "viewType" ) && 
							IsDefined( args.viewType ) && 
							$WebNode.WebNodeUtils.CheckViewType( args.viewType ) )

						url += Str.Format( "&viewType=%1", args.viewType )

					end

					//	Include next URL?

					if ( .fIncludeNextURL )

						url += "&nexturl=" + Web.Escape( IsDefined( nextURL ) ? nextURL : ._NextURL( args ) )

					end

					//	Include next URL?

				elseif ( .fIncludeNextURL )

					url += "?nexturl=" + Web.Escape( IsDefined( nextURL ) ? nextURL : ._NextURL( args ) )

				end

			end

			return url

		end

	endscript

end
