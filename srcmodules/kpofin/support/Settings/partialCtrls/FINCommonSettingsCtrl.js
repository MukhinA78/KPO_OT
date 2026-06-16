app.controller('FINCommonSettingsCtrl', function($scope, $timeout) {
	gvars.controllerInstances['FINCommonSettingsCtrl'] = $scope;
	app.controllers['FINCommonSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsDictionaries : gvars.existsDictionaries,
		existsInvoiceTypes : gvars.existsInvoiceTypes,
		existsClassifications: gvars.existsClassifications,
		allInvoiceStatuses: gvars.allInvoiceStatuses,
		finInvoiceVendorDictionaryFields : [],
		settings : { mapRows:[], AoAMapRows:[] },
		wPopUpWindow : null,
		
		selectGroup : function(key, inArray, varName) {
			return app.controllers.mainCtrl.selectGroup(key, inArray, varName, $scope)
		},
		
		selectOtObject : function(pref, subtype, key, description) {
			return app.controllers.mainCtrl.selectOtObject(pref, subtype, key, description, $scope);
		},
		
		getCategoryAttr : function(catID){
			return app.controllers.mainCtrl.getCategoryAttr(catID);
		},
		
		getDictionaryFields : function(dictID) {
			return app.controllers.mainCtrl.getDictionaryFields(dictID);
		},
		prepareData: function(obj) {
			
			obj.proxyingCopyFolderID = (obj.proxyingCopyFolderID) ? parseInt(obj.proxyingCopyFolderID) : 0;
			obj.proxyingCopyFolderName = (obj.proxyingCopyFolderName) ? obj.proxyingCopyFolderName :'';
			
			obj.pdfParsingTempFolderID = (obj.pdfParsingTempFolderID) ? parseInt(obj.pdfParsingTempFolderID) : 0;
			obj.pdfParsingTempFolderName = (obj.pdfParsingTempFolderName) ? obj.pdfParsingTempFolderName :'';
			
			obj.xmlTemplateParentID = (obj.xmlTemplateParentID) ? parseInt(obj.xmlTemplateParentID) : 0;
			obj.xmlTemplateParentName = (obj.xmlTemplateParentName) ? obj.xmlTemplateParentName :'';
			
			obj.invAccountantsParentID = (obj.invAccountantsParentID) ? parseInt(obj.invAccountantsParentID) : 0;
			obj.invAccountantsParentName = (obj.invAccountantsParentName) ? obj.invAccountantsParentName :'';
			
			obj.invGeneralAccountantsParentID = (obj.invGeneralAccountantsParentID) ? parseInt(obj.invGeneralAccountantsParentID) : 0;
			obj.invGeneralAccountantsParentName = (obj.invGeneralAccountantsParentName) ? obj.invGeneralAccountantsParentName :'';
			
			obj.FinanceInvoicesCategoryID = (obj.FinanceInvoicesCategoryID) ? parseInt(obj.FinanceInvoicesCategoryID) : 0;
			obj.ESFRegNumAttributeID = (obj.ESFRegNumAttributeID) ? parseInt(obj.ESFRegNumAttributeID) : 0;
			obj.BTPReferenceIDAttributeID = (obj.BTPReferenceIDAttributeID) ? parseInt(obj.BTPReferenceIDAttributeID) : 0;
			obj.AccountantAttributeID = (obj.AccountantAttributeID) ? parseInt(obj.AccountantAttributeID) : 0;
			obj.SeniorAccountantAttributeID = (obj.SeniorAccountantAttributeID) ? parseInt(obj.SeniorAccountantAttributeID) : 0;
			obj.SectionHeadAttributeID = (obj.SectionHeadAttributeID) ? parseInt(obj.SectionHeadAttributeID) : 0;
			
			obj.invDepartmentsParentID = (obj.invDepartmentsParentID) ? parseInt(obj.invDepartmentsParentID) : 0;
			obj.invDepartmentsParentName = (obj.invDepartmentsParentName) ? obj.invDepartmentsParentName :'';
			
			obj.UrgentUploadFolderID = (obj.UrgentUploadFolderID) ? parseInt(obj.UrgentUploadFolderID) : 0;
			obj.UrgentUploadFolderName = (obj.UrgentUploadFolderName) ? obj.UrgentUploadFolderName :'';
			
			obj.invRegistratorsParentID = (obj.invRegistratorsParentID) ? parseInt(obj.invRegistratorsParentID) : 0;
			obj.invRegistratorsParentName = (obj.invRegistratorsParentName) ? obj.invRegistratorsParentName :'';
			
			obj.invSHParentID = (obj.invSHParentID) ? parseInt(obj.invSHParentID) : 0;
			obj.invSHParentName = (obj.invSHParentName) ? obj.invSHParentName :'';
			
			obj.invAPMParentID = (obj.invAPMParentID) ? parseInt(obj.invAPMParentID) : 0;
			obj.invAPMParentName = (obj.invAPMParentName) ? obj.invAPMParentName :'';
			
			obj.invTreasureParentID = (obj.invTreasureParentID) ? parseInt(obj.invTreasureParentID) : 0;
			obj.invTreasureParentName = (obj.invTreasureParentName) ? obj.invTreasureParentName :'';
			
			obj.invArchiveParentID = (obj.invArchiveParentID) ? parseInt(obj.invArchiveParentID) : 0;
			obj.invArchiveParentName = (obj.invArchiveParentName) ? obj.invArchiveParentName :'';
			
			obj.invParentID = (obj.invParentID) ? parseInt(obj.invParentID) : 0;
			obj.invParentName = (obj.invParentName) ? obj.invParentName :'';
			
			obj.invMrrQueryID = (obj.invMrrQueryID) ? parseInt(obj.invMrrQueryID) : 0;
			obj.invMrrQueryName = (obj.invMrrQueryName) ? obj.invMrrQueryName :'';
			
			obj.invArchiveReceivedParentID = (obj.invArchiveReceivedParentID) ? parseInt(obj.invArchiveReceivedParentID) : 0;
			obj.invArchiveReceivedParentName = (obj.invArchiveReceivedParentName) ? obj.invArchiveReceivedParentName :'';
			
			obj.accountantGroupID = (obj.accountantGroupID) ? parseInt(obj.accountantGroupID) : 0;
			obj.seniorAccountantsGroupID = (obj.seniorAccountantsGroupID) ? parseInt(obj.seniorAccountantsGroupID) : 0;
			obj.SHGroupID = (obj.SHGroupID) ? parseInt(obj.SHGroupID) : 0;
			obj.registratorsGroupID = (obj.registratorsGroupID) ? parseInt(obj.registratorsGroupID) : 0;
			
			obj.archiveGroupID = (obj.archiveGroupID) ? parseInt(obj.archiveGroupID) : 0;
			obj.treasuryGroupID = (obj.treasuryGroupID) ? parseInt(obj.treasuryGroupID) : 0;
			obj.financeGroupID = (obj.financeGroupID) ? parseInt(obj.financeGroupID) : 0;
			obj.stampingGroupID = (obj.stampingGroupID) ? parseInt(obj.stampingGroupID) : 0;
			obj.APGroupID = (obj.APGroupID) ? parseInt(obj.APGroupID) : 0;
			obj.OnlyFinanceGroupID = (obj.OnlyFinanceGroupID) ? parseInt(obj.OnlyFinanceGroupID) : 0;
			obj.FinanceUsersGroupID = (obj.FinanceUsersGroupID) ? parseInt(obj.FinanceUsersGroupID) : 0;
			
			obj.finInvoiceVendorDictionaryID = (obj.finInvoiceVendorDictionaryID) ? obj.finInvoiceVendorDictionaryID : null;
			obj.finInvoiceStatusesDictionaryID = (obj.finInvoiceStatusesDictionaryID) ? obj.finInvoiceStatusesDictionaryID : null;
			obj.finInvBusIdNumderFieldID = (obj.finInvBusIdNumderFieldID) ? obj.finInvBusIdNumderFieldID : null;
			
			obj.AssignmentAttributeID = (obj.AssignmentAttributeID) ? obj.AssignmentAttributeID : null;
			obj.InvoicesTypeAttributeID = (obj.InvoicesTypeAttributeID) ? obj.InvoicesTypeAttributeID : null;
			obj.InvoicesTypeMaterialValue = (obj.InvoicesTypeMaterialValue) ? obj.InvoicesTypeMaterialValue : null;
			obj.InvoicesTypeServiceValue = (obj.InvoicesTypeServiceValue) ? obj.InvoicesTypeServiceValue : null;
			obj.XMLTagForInvoiceType = (obj.XMLTagForInvoiceType) ? obj.XMLTagForInvoiceType :'';
			obj.CompanyNameAttributeID = (obj.CompanyNameAttributeID) ? parseInt(obj.CompanyNameAttributeID) : 0;
			obj.CommentAttributeID = (obj.CommentAttributeID) ? parseInt(obj.CommentAttributeID) : 0;
			obj.VendorCodeAttributeID = (obj.VendorCodeAttributeID) ? parseInt(obj.VendorCodeAttributeID) : 0;
			obj.FIAttributeID = (obj.FIAttributeID) ? parseInt(obj.FIAttributeID) : 0;
			obj.AOADNNumberAttributeID = (obj.AOADNNumberAttributeID) ? parseInt(obj.AOADNNumberAttributeID) : 0;
			obj.ReferenceAttributeID = (obj.ReferenceAttributeID) ? parseInt(obj.ReferenceAttributeID) : 0;
			obj.InvoiceDateAttributeID = (obj.InvoiceDateAttributeID) ? parseInt(obj.InvoiceDateAttributeID) : 0;
			obj.DueDateAttributeID = (obj.DueDateAttributeID) ? parseInt(obj.DueDateAttributeID) : 0;
			obj.DepartamentPerformerAttributeID = (obj.DepartamentPerformerAttributeID) ? parseInt(obj.DepartamentPerformerAttributeID) : 0;
			obj.PriorityAttributeID = (obj.PriorityAttributeID) ? parseInt(obj.PriorityAttributeID) : 0;
			
			obj.ClearingDateAttributeID = (obj.ClearingDateAttributeID) ? parseInt(obj.ClearingDateAttributeID) : 0;
			obj.ClearingDocumentAttributeID = (obj.ClearingDocumentAttributeID) ? obj.ClearingDocumentAttributeID : 0;
			obj.ClearingAmountTRAttributeID = (obj.ClearingAmountTRAttributeID) ? obj.ClearingAmountTRAttributeID : 0;
			obj.ClearingAmountBEAttributeID = (obj.ClearingAmountBEAttributeID) ? obj.ClearingAmountBEAttributeID : 0;
			obj.DocumentArchivedAttributeID = (obj.DocumentArchivedAttributeID) ? parseInt(obj.DocumentArchivedAttributeID) : 0;
			obj.TransferDateToUDAttributeID = (obj.TransferDateToUDAttributeID) ? parseInt(obj.TransferDateToUDAttributeID) : 0;
			obj.TransferDateFromUDAttributeID = (obj.TransferDateFromUDAttributeID) ? parseInt(obj.TransferDateFromUDAttributeID) : 0;
			obj.TransferDateToTreasuryAttributeID = (obj.TransferDateToTreasuryAttributeID) ? parseInt(obj.TransferDateToTreasuryAttributeID) : 0;
			
			obj.CurrencyAttributeID = (obj.CurrencyAttributeID) ? parseInt(obj.CurrencyAttributeID) : 0;
			obj.StatusAttributeID = (obj.StatusAttributeID) ? parseInt(obj.StatusAttributeID) : 0;
			obj.IsOffsetAttributeID = (obj.IsOffsetAttributeID) ? parseInt(obj.IsOffsetAttributeID) : 0;
			obj.PostingYearAttributeID = (obj.PostingYearAttributeID) ? parseInt(obj.PostingYearAttributeID) : 0;
			obj.DepartmentCodeAttributeID = (obj.DepartmentCodeAttributeID) ? parseInt(obj.DepartmentCodeAttributeID) : 0;
			obj.IsInvoiceAttributeID = (obj.IsInvoiceAttributeID) ? parseInt(obj.IsInvoiceAttributeID) : 0;
			obj.StatusNewInvoice = (obj.StatusNewInvoice) ? parseInt(obj.StatusNewInvoice) : 0;
			obj.StatusMoAchecked = (obj.StatusMoAchecked) ? parseInt(obj.StatusMoAchecked) : 0;
			obj.StatusForApproval = (obj.StatusForApproval) ? parseInt(obj.StatusForApproval) : 0;
			obj.StatusForPosting = (obj.StatusForPosting) ? parseInt(obj.StatusForPosting) : 0;
			obj.ToTravelRequestStore = (obj.ToTravelRequestStore) ? parseInt(obj.ToTravelRequestStore) : 0;
			obj.ToTravelOffset = (obj.ToTravelOffset) ? parseInt(obj.ToTravelOffset) : 0;
			obj.StatusAddSupporting = (obj.StatusAddSupporting) ? parseInt(obj.StatusAddSupporting) : 0;
			obj.StatusToTreasury = (obj.StatusToTreasury) ? parseInt(obj.StatusToTreasury) : 0;
			obj.StatusToArchive = (obj.StatusToArchive) ? parseInt(obj.StatusToArchive) : 0;
			obj.StatusToRecieved = (obj.StatusToRecieved) ? parseInt(obj.StatusToRecieved) : 0;
			obj.StatusFromUser = (obj.StatusFromUser) ? parseInt(obj.StatusFromUser) : 0;
			obj.StatusToAPM = (obj.StatusToAPM) ? parseInt(obj.StatusToAPM) : 0;
			obj.StatusProblemInvoice = (obj.StatusProblemInvoice) ? parseInt(obj.StatusProblemInvoice) : 0;
			obj.StatusReturnedForCorrection = (obj.StatusReturnedForCorrection) ? parseInt(obj.StatusReturnedForCorrection) : 0;
			obj.StatusReturnToAP = (obj.StatusReturnToAP) ? parseInt(obj.StatusReturnToAP) : 0;
			obj.StatusReturnToRegistrator = (obj.StatusReturnToRegistrator) ? parseInt(obj.StatusReturnToRegistrator) : 0;
			obj.StatusInProcess = (obj.StatusInProcess) ? parseInt(obj.StatusInProcess) : 0;
			obj.AdvanceRejected = (obj.AdvanceRejected) ? parseInt(obj.AdvanceRejected) : 0;
			obj.StatusCancelled = (obj.StatusCancelled) ? parseInt(obj.StatusCancelled) : 0;
			obj.InvoicesTypeCorporateCardValue = (obj.InvoicesTypeCorporateCardValue) ? parseInt(obj.InvoicesTypeCorporateCardValue) : 0;
			
			obj.FinanceInvoicesClassificationID = (obj.FinanceInvoicesClassificationID) ? parseInt(obj.FinanceInvoicesClassificationID) : 0;
			
			obj.FinanceCompoundInvoicesClassificationID = (obj.FinanceCompoundInvoicesClassificationID) ? parseInt(obj.FinanceCompoundInvoicesClassificationID) : 0;
			obj.FinanceInvoicesDepClassificationID = (obj.FinanceInvoicesDepClassificationID) ? parseInt(obj.FinanceInvoicesDepClassificationID) : 0;
			obj.FinanceParseInvoicesClassificationID = (obj.FinanceParseInvoicesClassificationID) ? parseInt(obj.FinanceParseInvoicesClassificationID) : 0;
			
			obj.withOutRestriction = (obj.withOutRestriction) ? true : false;
			obj.runFinStructureJob = (obj.runFinStructureJob) ? true : false;
			return obj
		},
		saveSettings : function(){
			if($scope.settings) {
				var item,i;
				
				var newObj = $.extend(true, {}, $scope.settings);
				
				newObj = $scope.prepareData(newObj);
				for(i = 0; i < newObj.mapRows.length; i++){
					if(newObj.mapRows[i].TagName || newObj.mapRows[i].ValueTagName || newObj.mapRows[i].AlternativeValueTagName
						|| newObj.mapRows[i].AttrID || newObj.mapRows[i].DictID 
						|| newObj.mapRows[i].DictFieldID 
					) {
						newObj.mapRows[i].AttrID = (newObj.mapRows[i].AttrID) ? parseInt(newObj.mapRows[i].AttrID) : 0;
						newObj.mapRows[i].DictID = (newObj.mapRows[i].DictID) ? parseInt(newObj.mapRows[i].DictID) : 0;
						newObj.mapRows[i].DictFieldID = (newObj.mapRows[i].DictFieldID) ? parseInt(newObj.mapRows[i].DictFieldID) : 0;
						
						if(newObj.mapRows[ i ][ '$$hashKey' ]) {
							delete newObj.mapRows[ i ][ '$$hashKey' ];
						}
						if(newObj.mapRows[ i ][ 'DictFieldsData' ]) {
							delete newObj.mapRows[ i ][ 'DictFieldsData' ];
						}
					} else {
						newObj.mapRows.splice(i, 1);
					}
				}
				
				for(i = 0; i < newObj.AoAMapRows.length; i++){
					if(newObj.AoAMapRows[i].TagName || newObj.AoAMapRows[i].ValueTagName || newObj.AoAMapRows[i].AlternativeValueTagName
						|| newObj.AoAMapRows[i].AttrID || newObj.AoAMapRows[i].DictID 
						|| newObj.AoAMapRows[i].DictFieldID 
					) {
						newObj.AoAMapRows[i].AttrID = (newObj.AoAMapRows[i].AttrID) ? parseInt(newObj.AoAMapRows[i].AttrID) : 0;
						newObj.AoAMapRows[i].DictID = (newObj.AoAMapRows[i].DictID) ? parseInt(newObj.AoAMapRows[i].DictID) : 0;
						newObj.AoAMapRows[i].DictFieldID = (newObj.AoAMapRows[i].DictFieldID) ? parseInt(newObj.AoAMapRows[i].DictFieldID) : 0;
						
						if(newObj.AoAMapRows[ i ][ '$$hashKey' ]) {
							delete newObj.AoAMapRows[ i ][ '$$hashKey' ];
						}
						if(newObj.AoAMapRows[ i ][ 'DictFieldsData' ]) {
							delete newObj.AoAMapRows[ i ][ 'DictFieldsData' ];
						}
					} else {
						newObj.AoAMapRows.splice(i, 1);
					}
				}
				
				$scope.modalScope.loading("Please, wait.");
				
				return Promise.resolve($.ajax({
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.saveSettings",
						"data"	:	JSON.stringify(newObj)
					}
				}))
				.then(function(res){
					if(res.ok) {
						$scope.modalScope.alert("Message", $scope.gv.tr.successfullySaved, "message");
						return null;
					} else {
						throw new Error(res.errMsg);
					}
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(function() { $scope.$apply(); });
				})
			}
		},
		
		addAttrMapRow : function() {
			$scope.settings.mapRows.push({
					"TagName":"",
					"ValueTagName":"",
					"DictID":null,
					"DictFieldID":null
				}
			);
			setTimeout(function(){
				$scope.$apply();
			});
		},
		
		addAttrAoAMapRow : function() {
			$scope.settings.AoAMapRows.push({
					"TagName":"",
					"ValueTagName":"",
					"DictID":null,
					"DictFieldID":null
				}
			);
			setTimeout(function(){
				$scope.$apply();
			});
		},
		
		delAttrMapRow : function(key) {
			var row = _.remove($scope.settings.mapRows, { "$$hashKey":key });
			setTimeout(function(){ 
				$scope.$apply();
			});
		},
		
		delAttrAoAMapRow : function(key) {
			var row = _.remove($scope.settings.AoAMapRows, { "$$hashKey":key });
			setTimeout(function(){ 
				$scope.$apply();
			});
		},
		
		changeFinInvCategory : function() {
			$scope.modalScope.loading("Please, wait.");
			return $scope.getCategoryAttr($scope.settings.FinanceInvoicesCategoryID)
			.then(function(res){
				$scope.invoiceCatattrsData = res;
				$scope.modalScope.close();
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally(function() {
				setTimeout(function() { $scope.$apply(); });
			})
		},
		
		changeAttribute : function(rowkey) {
			var row;
			if(rowkey) {
				row = _.find($scope.settings.mapRows, { "$$hashKey": rowkey });
			}
			if(row) {
				row.AttrType = 0;
				for(attr of $scope.invoiceCatattrsData) {
					if(attr.ID == row.AttrID) {
						row.AttrType = attr.Type;
						break;
					}
				}
			}
		},
		
		changeAoAAttribute : function(rowkey) {
			var row;
			if(rowkey) {
				row = _.find($scope.settings.AoAMapRows, { "$$hashKey": rowkey });
			}
			if(row) {
				row.AttrType = 0;
				for(attr of $scope.invoiceCatattrsData) {
					if(attr.ID == row.AttrID) {
						row.AttrType = attr.Type;
						break;
					}
				}
			}
		},
		
		changeDictionary : function(dictID, key, rowkey) {
			var row;
			if(rowkey) {
				row = _.find($scope.settings.mapRows, { "$$hashKey": rowkey });
			}
			if(row) {
				$scope.modalScope.loading("Please, wait.");
				var rowDictID = row.DictID;
				return $scope.getDictionaryFields(rowDictID)
				.then(function(res) {
					row.DictFieldsData = res;
					$scope.modalScope.close();
				})	
				.caught(function(err) {
					setTimeout(function() { 
						$scope.modalScope.alert("Error", err.message);
					});
				})
			} else {
				$scope.modalScope.loading("Please, wait.");
				return $scope.getDictionaryFields(dictID)
				.then(function(res){
					$scope[ key ] = res;
					$timeout(function() {
						$scope.$apply();
					});
					$scope.modalScope.close();
				})	
				.caught(function(err) {
					setTimeout(function() { 
						$scope.modalScope.alert("Error", err.message);
					});
				})
			}
		},
		
		changeAoADictionary : function(dictID, key, rowkey) {
			var row;
			if(rowkey) {
				row = _.find($scope.settings.AoAMapRows, { "$$hashKey": rowkey });
			}
			if(row) {
				$scope.modalScope.loading("Please, wait.");
				var rowDictID = row.DictID;
				return $scope.getDictionaryFields(rowDictID)
				.then(function(res) {
					row.DictFieldsData = res;
					$scope.modalScope.close();
				})	
				.caught(function(err) {
					setTimeout(function() { 
						$scope.modalScope.alert("Error", err.message);
					});
				})
			} else {
				$scope.modalScope.loading("Please, wait.");
				return $scope.getDictionaryFields(dictID)
				.then(function(res){
					$scope[ key ] = res;
					$timeout(function() {
						$scope.$apply();
					});
					$scope.modalScope.close();
				})	
				.caught(function(err) {
					setTimeout(function() { 
						$scope.modalScope.alert("Error", err.message);
					});
				})
			}
		},
		
		init : function() {
			if(!$scope.isInit) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		initData : function() {
			$scope.settings = gvars.settings;
			if(!$scope.settings.mapRows){
				$scope.settings.mapRows = [];
			}
			if(!$scope.settings.AoAMapRows){
				$scope.settings.AoAMapRows = [];
			}
			
			
			if(Object.keys($scope.settings).length == 0){
				return true;
			}
			$scope.settings = $scope.prepareData($scope.settings);
			
			$scope.modalScope.loading("Please, wait.");
			return Promise.all([	$scope.getCategoryAttr($scope.settings.FinanceInvoicesCategoryID),
									$scope.getDictionaryFields($scope.settings.finInvoiceVendorDictionaryID) ])
			.spread(function(cats, finInvDictFields){
				
				$scope.invoiceCatattrsData = cats;
				$scope.finInvoiceVendorDictionaryFields = finInvDictFields;
				const mapRowsAll = $scope.settings.mapRows.concat($scope.settings.AoAMapRows);
				return Promise.map(mapRowsAll, function(row) {
					if(row.DictID) {
						return $scope.getDictionaryFields(row.DictID)
						.then(function(resAttrs){
							row.DictFieldsData = resAttrs;
						})
					} else {
						return true
					}
				})
				.then(function(){
					$scope.modalScope.close();
					return true;
				})
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally(function() {
				setTimeout(function() { $scope.$apply(); });
			});
		}
	}
	
	$scope.initInterval = window.setInterval(function() {
		
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope = $.extend($scope, scopeBody);
			$scope.init();
		}
	}, 10);
})