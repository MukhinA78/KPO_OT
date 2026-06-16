package KPOFIN::NodeCallbacks::MoveInvoice

public object MoveInvoiceTravelRequest inherits KPOFIN::NodeCallbacks::MoveInvoice::MoveInvoiceDo
	
	function assoc doTravelRequestLogicWithoutRestriction(object prgCtx, dynamic settings, dynamic trSettings, dapinode node, assoc updateInfo, string logicalParent)
		
		record vr
		if (isFeature(updateInfo, "valueChanges") && isDefined(updateInfo.valueChanges))
			
			for vr in updateInfo.valueChanges
				
				if (vr.AttrID == settings.FIAttributeID && vr.CatID == settings.FinanceInvoicesCategoryID &&
					vr.old != vr.new)
					
					$KPOFIN.CallBackUtils.renameCompaundOnForApproval(prgCtx, settings, node, updateInfo)
					DAPI.RefreshNode(node)
					break
				end
			end
		end
		
		assoc res, ch = .doCommonTravelRequestLogic(prgCtx, settings, trSettings, node, updateInfo, logicalParent)
		
		if (ch.proceed)
			
			if (ch.status == settings.StatusCancelled)
				
				return .doLogicCancelled(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusToRecieved) // to archive
				
				return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.AdvanceRejected) // to travel store/advace rejected 
				
				return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusToTreasury)
				
				list catKeys = Assoc.Keys(updateInfo.attrData.fData)
				dynamic catKey = catKeys[1]
				assoc valuesData = updateInfo.attrData.fData.(catKey)
				dynamic attrDataValues = valuesData.Values[ 1 ]
				$KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
				res = $KPOFIN.CallBackUtils.renameCompaundOnForApproval( prgCtx, settings, node, updateInfo )
				if( !res.ok )
					return res
				end
				DAPI.RefreshNode(node)
				return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.ToTravelOffset)
				
				return .doLogicToTravelOffset(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusNewInvoice)
				
				return .doRegistratorsLogicNewInvoice(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusForPosting)
				
				return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusAddSupporting)
				
				res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
				if (!res.ok)
					return res
				end
				DAPI.RefreshNode(node)
				return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
			elseif (ch.status == settings.StatusProblemInvoice)
				
				res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
				if (!res.ok)
					return res
				end
				DAPI.RefreshNode(node)
				return .doAccountantsLogicToProblemInvoice(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusInProcess)
				
				res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
				if (!res.ok)
					return res
				end
				DAPI.RefreshNode(node)
				return .doAccountantsLogicToInProcess(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusForApproval)
				
				return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusToAPM)
				
				return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusReturnToAP)
				
				return .doTreasuryLogicForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusMoAchecked)
				
				return .doRegistratorsLogicMoAchecked(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusFromUser)
				
				return .doDepartmentsLogicFromUser(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.ToTravelRequestStore) // return to Travel Request Store
			
				return .doTreasuryLogicToTravelRequest(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (ch.status == settings.StatusReturnedForCorrection)
				return .doGeneralAccountantsLogicReturnForCorrection(prgCtx, settings, node, updateInfo, logicalParent)			
			end
		end
		
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function assoc doTravelRequestLogic(object prgCtx, dynamic settings, dynamic trSettings, dapinode node, assoc updateInfo, string logicalParent)
		
		assoc res = .doCommonTravelRequestLogic(prgCtx, settings, trSettings, node, updateInfo, logicalParent)
		if (res.proceed)
			
			if (res.status == settings.StatusToRecieved) // to archive
				
				return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (res.status == settings.StatusToTreasury)
				
				return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (res.status == settings.ToTravelOffset)
				
				return .doLogicToTravelOffset(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (res.status == settings.StatusNewInvoice)
				
				return .doRegistratorsLogicNewInvoice(prgCtx, settings, node, updateInfo, logicalParent)
			elseif (res.status == settings.StatusForPosting)
				
				return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
			end
		end
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	private function assoc doCommonTravelRequestLogic(object prgCtx, dynamic settings, dynamic trSettings, dapinode node, assoc updateInfo, string logicalParent)
		
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{ "ok":true, "errMsg": "", "proceed":false }
		end
		
		integer accountantID, savedAccountantID
		//get FI Value
		assoc FIData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.FIAttributeID)
		
		string FIValue = ''
		if (FIData.ok || isDefined(FIData.value[1]))
			
			FIValue = FIData.value[1]
		end
		
		assoc AccountantData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
		
		if (AccountantData.ok || isDefined(AccountantData.value[1]))
			
			savedAccountantID = AccountantData.value[1]
		end
		
		if (!savedAccountantID && IsDefined(FIValue) && length(FIValue) > 2)
			
			if (FIValue[:2] == '68')
				
				accountantID = trSettings.FI68AccountantMakerID
			end
			if (FIValue[:2] == '17')
				
				accountantID = trSettings.FI17AccountantMakerID
			end
			
			if (accountantID)
				
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
				assoc nodeData = llnode.NodeCategoriesGet(node)
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.AccountantAttributeID,
					accountantID)
				llnode.NodeCategoriesUpdate(node, nodeData.attrData)
			end
		end
		
		return assoc{ "ok":true, "errMsg": "", "proceed":true, "status": ch.status}
	end
end