package KPOFIN::AdminRequestHandlers::Tools

public Object moveCompoundsToBWs inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		assoc retVal = assoc{ "ok": true, "params":"Use param &fullData=true for return full data of query to json," + 
			" use param &start=true for start process moving compounds inside workspaces, " +
			" use param &limit=10 to limit processing nodes" } 
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		Assoc BWsettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofinmn', 'archiveAgentSettings' )
		
		if ( isError( BWsettings ) || isUnDefined( BWsettings ) )
			retVal.errMsg = "kpofinmn.archiveAgentSettings not found in KINI"
			retVal.ok = false
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retVal ) )
		end
		
		string query = " with bws as ( " +
		" select dtbw.ParentID, dtbw.DataID, dtbw.Name, bwYear.ValStr as Year, bwFI.ValStr as FI from DTree dtbw " +
		" inner join DTreeAncestors a on a.AncestorID = %1 and a.DataID = dtbw.DataID " +
		" inner join LLAttrData bwFI on bwFI.DefID = %2 and bwFI.AttrID = %4 and bwFI.ID = dtbw.DataID and bwFI.VerNum = dtbw.VersionNum " +
		" inner join LLAttrData bwYear on bwYear.DefID = %2 and bwYear.AttrID = %5 and bwYear.ID = dtbw.DataID and bwYear.VerNum = dtbw.VersionNum " +
		" where dtbw.SubType = 848), " +
		" compounds as( " +
		" select dt.ParentID, dt.DataID, dt.Name, y.Attr_Year as Year, compFI.ValStr as FI " +
		" from DTree dt " +
		" inner join DTreeAncestors a on a.AncestorID = %1 and a.DataID = dt.DataID " +
		" inner join LLAttrData compFI on compFI.DefID = %3 and compFI.AttrID = %6 and compFI.ID = dt.DataID and compFI.VerNum = dt.VersionNum " +
		" inner join LLAttrData compYear on compYear.DefID = %3 and compYear.AttrID = %7 and compYear.ID = dt.DataID and compYear.VerNum = dt.VersionNum " +
		" inner join KPO_FIN_InvoiceYears y on y.Attr_RecordID = compYear.ValInt " +
		" where dt.SubType = 136) " +
		" select c.*, b.DataID as BWDataID, b.ParentID as BWParentID, '' as Status from compounds c " +
		" inner join bws b on c.FI = b.FI and c.Year = b.Year " +
		" where abs(c.ParentID) <> abs(b.DataID)"
		query = Str.Format(query, BWsettings.sourceFolderID, BWsettings.idCategoryBW, BWsettings.idCategoryCD, BWsettings.idAttrFI, BWsettings.idAttrYear,
		settings.FIAttributeID, settings.PostingYearAttributeID)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )

		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
		end
		RecArray data = res.data
		retVal.TotalCount = length(data)
		
		if IsFeature(r, "fullData")
			retVal.data = data
		end
		Integer limit = 10000
		if IsFeature(r, "limit")
			limit = Str.StringToInteger(r.limit)
		end
		Object Logger = $sscommon.LoggerSubsystem.getLogger('kpofin_moveCompoundsToBWs')
		if IsFeature(r, "start")
			record rec
			dapiNode	bwNode, folderNode, compoundNode
			object llNode
			retVal.success = 0
			retVal.logFile = "*kpofin_moveCompoundsToBWs.log"
			Integer i = 1
			for rec in data
				if i > limit
					break
				end
				i += 1
				bwNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, rec.BWDataID)
				if isError(bwNode)
					Logger.logError("BW GetNodeByID: %nodeid%. %message%", assoc{'message':Str.String(bwNode), 'nodeid':rec.BWDataID})
					rec.status = Str.Format("Error: %1", Str.String(bwNode))
					continue
				end
				llNode = $LLIAPI.LLNodeSubsystem.GetItem( bwNode.pSubType )
				
				folderNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, rec.ParentID)
				if isError(folderNode)
					Logger.logError("folderNode GetNodeByID: %nodeid%. %message%", assoc{'message':Str.String(folderNode), 'nodeid':rec.ParentID})
					rec.status = Str.Format("Error: %1", Str.String(folderNode))
					continue
				end
				// first step: move bw inside currency folder 
				if rec.BWParentID != rec.ParentID // check compound and bw on the same level in folder
					res = llNode.NodeMove( bwNode, folderNode )
					if( !res.ok )
						Logger.logError("NodeMove bwNode: %nodeid%, folderNode: %folderNode%  %message%", assoc{'message':res.errMsg, 'nodeid':rec.BWDataID, 'folderNode': rec.ParentID})
						rec.status = Str.Format("Error: %1", res.errMsg)
						continue
					end
				end
				// second step: move compound inside bw
				compoundNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, rec.DataID)
				if isError(compoundNode)
					Logger.logError("Compound GetNodeByID: %nodeid%. %message%", assoc{'message':Str.String(compoundNode), 'nodeid':rec.DataID})
					rec.status = Str.Format("Error: %1", Str.String(compoundNode))
					continue
				end
				llNode = $LLIAPI.LLNodeSubsystem.GetItem( compoundNode.pSubType )
				res = llNode.NodeMove(compoundNode, bwNode)
				if( !res.ok )
					Logger.logError("NodeMove compoundNode: %nodeid%, bwNode: %bwNode%  %message%", assoc{'message':res.errMsg, 'nodeid':rec.DataID, 'bwNode': rec.BWDataID})
					rec.status = Str.Format("Error: %1", res.errMsg)
					continue
				end
				rec.status = "OK"
				retVal.success += 1  
			end
			retVal.errors = retVal.TotalCount > limit ? limit - retVal.success : retVal.TotalCount - retVal.success
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retVal ) )
	end
end
