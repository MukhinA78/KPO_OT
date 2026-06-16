package KPOINTEGRATIONS::WebNodeCmd

public object AddRelatedActivity inherits KPOINTEGRATIONS::WebNodeCmd::WebNodeCmd

	override	Boolean	fEnabled = TRUE
	override	Dynamic	fName = [PAWDLINKS.AddRelatedActivity]
	override	Integer	fMenuSectionID = 2
	override	String	fQueryString = 'func=pawdlinks.ShowActivityData&objId=%1'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
	
		return	{ 144, 136 }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		Dynamic		cRet, cl, clssif, cRet2
		DAPINODE	dNode
		
		//-----------Is this post-award object---------------------------------------------------------
		cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		cRet2 = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDLINKS', 'PAWDLINKSSETTINGS' )
		
		if IsNotError( cRet ) && IsDefined( cRet ) && IsNotError( cRet2 ) && IsDefined( cRet2 )
			
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain ) && IsFeature( cRet2, 'classPreAward' ) && IsDefined( cRet2.classPreAward )
				
				dNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, node.DataID )
				
				if IsNotError( dNode ) && IsDefined( dNode )
					
					clssif = $Doctemplates.Util.GetClassifications( prgCtx, dNode, TRUE )
					
					if ( clssif.ok )
						
						for cl in clssif.data
							
							if ( cl.pID == cRet2.classPreAward )
								
								return FALSE
							end
						end
						
						for cl in clssif.data
							
							if ( cl.pID == cRet.classMain )
								
								return TRUE
							end
						end
					end
				end
			end
		end
		//---------------------------------------------------------------------------------------------
		
		return FALSE
	end
	
	override function void __Init()
		
		if ._Enabled()
			
			List	nodetypes = ._Nodetypes()
			Object	obj = OS.NewTemp( this )
			String	signature = .Signature()
			
			this.fPerms = $PModify 
			
			//	Are nodetypes specified?
			if ( Type( nodetypes ) == ListType && \
				 Length( nodetypes ) > 0 )
				
				String	cmdtype
				Integer	nodetype
				
				Frame	f = .fWebNodeCmdRegistry.Instance()
				
				//	Register this WebNodeCmd w/the specified WebNodes (nodetypes).
				for nodetype in nodetypes
					
					for cmdtype in ._CmdTypes()
						
						f.Add( nodetype, \
								cmdtype, \
								signature, \
								obj )
					end
				end
			else
				//	Register this as a global WebNodeCmd (w/the WebNodeCmd subsystem).
				$WebNode.WebNodeCmds.RegisterItem(	obj, \
													signature )
			end
			
			obj._SubclassInit()
		end
	end
end
