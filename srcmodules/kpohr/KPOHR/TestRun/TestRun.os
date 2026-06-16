package KPOHR::TestRun

public object TestRun inherits KPOHR::KpohrRoot
	public function void SetPermissions()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		Integer nodeID = 2869588 //binder
		Object		dapiCtx
		Object		llnode
		
		dapiCtx = prgCtx.DSession()
			
		DAPINODE node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, nodeID )
		
		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		
		List		changeList
		Assoc		addEntry
		Integer		rightID
		List		rightIDs = {2823301,1998642,2821980}
		for rightID in rightIDs
			addEntry = Assoc.CreateAssoc()
						
			addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = rightID
			addEntry.Permissions = $PRemoveNode
							
			changeList = { @changeList, addEntry }
		end
		
		res = llnode.NodeRightsUpdate( node, changeList )
		
		//res = llnode.NodeRightAdd(node, rightIDs[1], $PRemoveNode)
		echo(res)
		
		// ***
		// Sync the changes to the binder volume
		if !$cmbase.NodeUtils.IsSubBinder(prgCtx, node)
			Assoc syncStatus = $cmbase.NodeUtils.SyncAcl(prgCtx, node)
			if !syncStatus.OK
				echo("errrr")
			end
		end
		// ***	
		
		
		//res = llnode.NodeRightUpdate(node, DAPI.PERMTYPE_ACL, rightIDs[1], 258191)
		echo(res)
		
		
	end
	
	public function UpdatePermissionsForBinder()
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic			dbResults
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		Object		dapiCtx = prgCtx.DSession()
		
		String sqlStr = "select d.DataID from DTreeCore d " + \
  					" where d.ParentID = 1993248" + \
  					" and d.SubType = 31066"
  		dbResults = CAPI.Exec( LLConnect, sqlStr)
  		if IsNotError(dbResults) && Length(dbResults) > 0
  			Integer nodeID 
  			for nodeID in RecArray.ColumnToList(dbResults, "DataID")
  				$SSCOMMON.Utils.AgentLog("Node=" + Str.String(nodeID),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
  				DAPINODE node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, nodeID )
  				// Sync the changes to the binder volume
				if !$cmbase.NodeUtils.IsSubBinder(prgCtx, node)
					Assoc syncStatus = $cmbase.NodeUtils.SyncAcl(prgCtx, node)
					
					$SSCOMMON.Utils.AgentLog(Str.String(syncStatus),	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
					
				end
  			end
		else
			$SSCOMMON.Utils.AgentLog(dbResults,	"c:\OPENTEXT\logs\kpohr_permissions_set.txt")
		end
	end
	
	public function TestConsole()
		echo("AAAAAAAAAAAAAA!!")	
	end
	
	public function ReadConfigFile()
		echo ($KERNEL.SystemPreferences.GetPrefGeneral("OTHOME"))
		echo ($KERNEL.SystemPreferences.GetPref('thread_logs', 'logPath'))
	end
	
	public function readXml()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String xmlfileName = "C:\OPENTEXT\module\sscommon_16_2_0\categories.xml"
		Dynamic ret = $SSCOMMON.TemplateUtils.ParseXMLFile( prgCtx, xmlfileName)
		echo(Str.String(ret))
	end
	
	public function CheckError()
		echo("AAAAAAAAAAAAAA!!")	
		echo(Error.IntToError(681705475))
		echo("AAAAAAAAAAAAAA!!")	
	end
	
end
