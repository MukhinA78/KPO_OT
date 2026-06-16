package KPODICTIONARIES::WFEventScripts

public object MultipleDictionary inherits KPODICTIONARIES::WFEventScripts::EventScripts
	
	public		String	fKPO_RecalculateMDictAttsValues = 'KPO: Recalculation values of "multiple dictionary" attributes'
	override	Boolean	fEnabled = true
	
	public script KPO_RecalculateMDictAttsValues
	
		function Dynamic KPO_RecalculateMDictAttsValues(\
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined)
			
			boolean		ok = true, attrsIsFind = false
			object		pkgType, wSession = prgCtx.WSession()
			recarray	array = $WFMain.WAPIPkg.LoadWorkData(prgCtx, work)
			assoc		data
			string		errMsg
			
			data.Id = workID
			if !isError(array) && isDefined(array) && Length(array) > 0
				
				dynamic r
				for r in array
					
					Object dataType = $WFMain.WFPackageSubsystem.GetItem({r.TYPE, r.SUBTYPE})
					dynamic oldVal, newVal, values
					if (IsDefined(dataType))
						
						if (dataType.OSName == 'WFAttributes')
						
							dynamic child, uData = r.USERDATA 
							values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
							for child in uData.Content.RootSet.Children
								if (child.Type == 620)
								
									attrsIsFind = true
									oldVal = values.(child.ID).Values[1]
									newVal = $KPODICTIONARIES.Utils.generateUniqueMValue(prgCtx)
									r.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].(child.ID).Values = {newVal}
									recalculateMDictionaryValue(prgCtx, oldVal, newVal)
								end
							end
						end
					end
					if (attrsIsFind)
					
						data.content = r.USERDATA.Content
						break
					end
				end
			end
			
			if (ok && attrsIsFind)
				
				pkgType = $WFMain.WFPackageSubsystem.GetItemByName('WFAttributes')
				assoc updateRes
				if (IsDefined(pkgType))
					
					updateRes = pkgType._UpdateAttributes(prgCtx, data)
					errMsg = updateRes.errsg
				end
				
				if (!wSession.EndTrans(updateRes.ok))
					
					ok = false
				end
			end
			
			return assoc{"ok":ok, "errMsg":errMsg}
		end
		
		function void recalculateMDictionaryValue(object prgCtx, integer oldVal, integer newVal)
			
			assoc res = $KPODICTIONARIES.MultyUtils.setValueByValue(prgCtx, newVal, oldVal)
			if (res.ok)
				
				res = $KPODICTIONARIES.MultyUtils.setHistoryValue(prgCtx, newVal)
			end
		end
	endscript
end
