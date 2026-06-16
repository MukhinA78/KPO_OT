package KPOMARKETING::EventScripts

public Object SetPerformers inherits KPOMARKETING::GeneralCallback

	public      String	fKPO_SetPerformers = 'KPO: Marketing: Set performers'
	
	override	Boolean	fEnabled = true
	
	string	_selectedPerformerAttrSuffics = 'Performer'
	
	string _performerUserAttrSuffics = 'Performer_User'
	
	public script KPO_SetPerformers
	
		function assoc KPO_SetPerformersExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )

			Assoc res, attrPerformetItem
			List attrPerformerList
			Integer countUpdated = 0
			string warningMessage
			
			RecArray workData = $WFMain.WAPIPkg.LoadWorkData(prgCtx, work)
			
			res = ._GetPerformerPairAttributes(workData)
			if(!res.Ok)
				$KPOMARKETING.LOG( Str.Format("SetPerformers failed: %1", res.errMsg))
				return res
			end
			if( !IsDefined(res.value) || Length(res.value) == 0)
				return $KPOMARKETING.OK()
			end
			attrPerformerList = res.value
			
			for attrPerformetItem in attrPerformerList
				
				if( !isDefined(attrPerformetItem.SelectedPerformerAttrName))
					warningMessage = Str.Format([KPOMARKETING.CantGetWorkAttributes], ._selectedPerformerAttrSuffics)
					$KPOMARKETING.LOG( Str.Format("SetPerformers warning: %1", warningMessage))
					continue
				end
				
				if( !isDefined(attrPerformetItem.UserPerformerAttrName))
					warningMessage = Str.Format([KPOMARKETING.CantGetWorkAttributes], ._performerUserAttrSuffics)
					$KPOMARKETING.LOG( Str.Format("SetPerformers warning: %1", warningMessage))
					continue
				end
				
				String selectedPerformer, wfSelectedPerformerAttrName = attrPerformetItem.SelectedPerformerAttrName 
				String wfNextPerformerAttrName = attrPerformetItem.UserPerformerAttrName
				
				Integer performerId
				Record	userRec
				
				//get selected performer
				res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, wfSelectedPerformerAttrName )
				if ( !res.ok )
					warningMessage = Str.Format([KPOMARKETING.AttrValueIsNotSet], wfSelectedPerformerAttrName)
					$KPOMARKETING.LOG( Str.Format("SetPerformers warning: %1", warningMessage))
					continue
				end
				
				if(!IsDefined(res.value))
					warningMessage = Str.Format([KPOMARKETING.AttrValueIsNotSet], wfSelectedPerformerAttrName)
					$KPOMARKETING.LOG( Str.Format("SetPerformers warning: %1", warningMessage))
					continue
				end
				
				//get login from string
				selectedPerformer = res.Value
				string login = ._GetLoginFromSelectedPerformerValue(selectedPerformer)
				
				//get user
				Object uapiCtx = prgCtx.USession().fSession
				RecArray recs = UAPI.GetUser(uapiCtx, login)
	 			if ( IsError( recs ) || Length( recs ) == 0 ) 
					string errMess = Str.Format([KPOMARKETING.CantFindUserByLogin], login)
					$KPOMARKETING.LOG( Str.Format("SetPerformers fail: %1", errMess))
	 				return $KPOMARKETING.ERR(errMess) 
				end
				userRec = recs[1]
				
				//set value wfNextPerformerAttrName
				if ( IsDefined( userRec ) && IsFeature( userRec, 'ID' ) && IsDefined( userRec.( 'ID' ) ) )
					
					performerId  = userRec.('ID')
					res = $KPOMARKETING.WorkUtils.UpdateWFAttrValueByName(prgCtx, work, workID, wfNextPerformerAttrName, performerId)
					if(!res.ok)
						warningMessage = Str.Format([KPOMARKETING.AttrUpdateFailed], wfSelectedPerformerAttrName, performerId)
						$KPOMARKETING.LOG( Str.Format("SetPerformers warning: %1 (error: %2)", warningMessage, res.errMsg))
					else
						countUpdated +=1
					end
				end
			end
			
			if( Length(attrPerformerList) == countUpdated )
				return $KPOMARKETING.OK()
			end
			
			string errMess = Str.Format([KPOMARKETING.NotAllPerformersUpdated])
			$KPOMARKETING.LOG( Str.Format("SetPerformers fail: %1", errMess))
	 		return $KPOMARKETING.ERR(errMess)
		end
	endscript
	
	/*
	* get login value, example: 'Nikolaeva Tatyana (NikolT)' => NikolT
	*/
	function string _GetLoginFromSelectedPerformerValue(string selectedPerformer)
		
		Dynamic names = Str.Elements(selectedPerformer, ' ')
		string login
		
		if( Length(names) > 0 )
			login = names[Length(names)]
			login = Str.ReplaceAll(login, '(', '')
			login = Str.ReplaceAll(login, ')', '')
		end
		
		return login
	end
	
	/*
	 get list pair attribute name:
	 	1) selected performer from list by user
	 	2) user attribute name, which will be updated by this event script (new value get from p.1)
	 For example: [{ SelectedPerformerAttrName: 'Next Performer',  UserPerformerAttrName: 'Next_Performer_User' }]
	 */
	
	function Assoc _GetPerformerPairAttributes( RecArray workData)
		
		List result = {}
		if !isError( workData ) && isDefined( workData ) && Length( workData ) > 0
			
			dynamic r
			for r in workData
				Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
								
				if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes')
					dynamic child, uData = r.USERDATA
					for child in uData.Content.RootSet.Children
						
						string prefixName = str.Replace(child.DisplayName, ._selectedPerformerAttrSuffics, '')
						if( (prefixName + ._selectedPerformerAttrSuffics) == child.DisplayName)
								
								Assoc item
								item.SelectedPerformerAttrName = child.DisplayName
								item.UserPerformerAttrName = ._GetUserPerformerAttrName(prefixName)
								result = List.SetAdd( result, item )
						end
						
					end
				end
			end
		end
		
		return Assoc{"ok":true, "value": result, "errMsg": undefined}
	end
	
	function String _GetUserPerformerAttrName(String prefixName)
		List _specialSimbols = {'/', '\', '&'}
		String simbol, userPerformerAttrName = Str.ReplaceAll( Str.Format("%1%2", prefixName, ._performerUserAttrSuffics), " ", "_")
		
		for simbol in _specialSimbols
			userPerformerAttrName = Str.ReplaceAll( userPerformerAttrName, simbol, "_" )
		end
		
		return userPerformerAttrName
	end
end