app.controller( 'EDPMCommonSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['EDPMCommonSettingsCtrl'] = $scope;
	app.controllers['EDPMCommonSettingsCtrl'] = $scope;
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
		settings : { mapRows:[] },
		wPopUpWindow : null,
		
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectOtObject : function( pref, subtype, key, description ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope );
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		getDictionaryFields : function( dictID ) {
			return app.controllers.mainCtrl.getDictionaryFields( dictID );
		},
		
		saveSettings : function(){
			if( $scope.settings ) {
				var item,i;
				
				var newObj = $.extend( true, {}, $scope.settings );
	/*			
				newObj.xmlTemplateParentID = ( newObj.xmlTemplateParentID ) ? parseInt( newObj.xmlTemplateParentID ) : 0;
				newObj.xmlTemplateParentName = ( newObj.xmlTemplateParentName ) ? newObj.xmlTemplateParentName :'';
				
				newObj.invAccountantsParentID = ( newObj.invAccountantsParentID ) ? parseInt( newObj.invAccountantsParentID ) : 0;
				newObj.invAccountantsParentName = ( newObj.invAccountantsParentName ) ? newObj.invAccountantsParentName :'';
				
				newObj.invGeneralAccountantsParentID = ( newObj.invGeneralAccountantsParentID ) ? parseInt( newObj.invGeneralAccountantsParentID ) : 0;
				newObj.invGeneralAccountantsParentName = ( newObj.invGeneralAccountantsParentName ) ? newObj.invGeneralAccountantsParentName :'';
				
				newObj.FinanceInvoicesCategoryID = ( newObj.FinanceInvoicesCategoryID ) ? parseInt( newObj.FinanceInvoicesCategoryID ) : 0;
				newObj.ESFRegNumAttributeID = ( newObj.ESFRegNumAttributeID ) ? parseInt( newObj.ESFRegNumAttributeID ) : 0;
				newObj.AccountantAttributeID = ( newObj.AccountantAttributeID ) ? parseInt( newObj.AccountantAttributeID ) : 0;
				newObj.SeniorAccountantAttributeID = ( newObj.SeniorAccountantAttributeID ) ? parseInt( newObj.SeniorAccountantAttributeID ) : 0;
				newObj.SectionHeadAttributeID = ( newObj.SectionHeadAttributeID ) ? parseInt( newObj.SectionHeadAttributeID ) : 0;
				
				newObj.invDepartmentsParentID = ( newObj.invDepartmentsParentID ) ? parseInt( newObj.invDepartmentsParentID ) : 0;
				newObj.invDepartmentsParentName = ( newObj.invDepartmentsParentName ) ? newObj.invDepartmentsParentName :'';
				
				newObj.UrgentUploadFolderID = ( newObj.UrgentUploadFolderID ) ? parseInt( newObj.UrgentUploadFolderID ) : 0;
				newObj.UrgentUploadFolderName = ( newObj.UrgentUploadFolderName ) ? newObj.UrgentUploadFolderName :'';
				
				newObj.invRegistratorsParentID = ( newObj.invRegistratorsParentID ) ? parseInt( newObj.invRegistratorsParentID ) : 0;
				newObj.invRegistratorsParentName = ( newObj.invRegistratorsParentName ) ? newObj.invRegistratorsParentName :'';
				
				newObj.invSHParentID = ( newObj.invSHParentID ) ? parseInt( newObj.invSHParentID ) : 0;
				newObj.invSHParentName = ( newObj.invSHParentName ) ? newObj.invSHParentName :'';
				
				newObj.invAPMParentID = ( newObj.invAPMParentID ) ? parseInt( newObj.invAPMParentID ) : 0;
				newObj.invAPMParentName = ( newObj.invAPMParentName ) ? newObj.invAPMParentName :'';
				
				newObj.invTreasureParentID = ( newObj.invTreasureParentID ) ? parseInt( newObj.invTreasureParentID ) : 0;
				newObj.invTreasureParentName = ( newObj.invTreasureParentName ) ? newObj.invTreasureParentName :'';
				
				newObj.invArchiveParentID = ( newObj.invArchiveParentID ) ? parseInt( newObj.invArchiveParentID ) : 0;
				newObj.invArchiveParentName = ( newObj.invArchiveParentName ) ? newObj.invArchiveParentName :'';
				
				newObj.invParentID = ( newObj.invParentID ) ? parseInt( newObj.invParentID ) : 0;
				newObj.invParentName = ( newObj.invParentName ) ? newObj.invParentName :'';

				
				newObj.invMrrQueryID = ( newObj.invMrrQueryID ) ? parseInt( newObj.invMrrQueryID ) : 0;
				newObj.invMrrQueryName = ( newObj.invMrrQueryName ) ? newObj.invMrrQueryName :'';
				
				newObj.invArchiveReceivedParentID = ( newObj.invArchiveReceivedParentID ) ? parseInt( newObj.invArchiveReceivedParentID ) : 0;
				newObj.invArchiveReceivedParentName = ( newObj.invArchiveReceivedParentName ) ? newObj.invArchiveReceivedParentName :'';
				
				newObj.accountantGroupID = ( newObj.accountantGroupID ) ? parseInt( newObj.accountantGroupID ) : 0;
				newObj.seniorAccountantsGroupID = ( newObj.seniorAccountantsGroupID ) ? parseInt( newObj.seniorAccountantsGroupID ) : 0;
				newObj.SHGroupID = ( newObj.SHGroupID ) ? parseInt( newObj.SHGroupID ) : 0;
				newObj.registratorsGroupID = ( newObj.registratorsGroupID ) ? parseInt( newObj.registratorsGroupID ) : 0;
				
				newObj.archiveGroupID = ( newObj.archiveGroupID ) ? parseInt( newObj.archiveGroupID ) : 0;
				newObj.treasuryGroupID = ( newObj.treasuryGroupID ) ? parseInt( newObj.treasuryGroupID ) : 0;
				newObj.financeGroupID = ( newObj.financeGroupID ) ? parseInt( newObj.financeGroupID ) : 0;
				newObj.stampingGroupID = ( newObj.stampingGroupID ) ? parseInt( newObj.stampingGroupID ) : 0;
				newObj.APGroupID = ( newObj.APGroupID ) ? parseInt( newObj.APGroupID ) : 0;
				newObj.OnlyFinanceGroupID = ( newObj.OnlyFinanceGroupID ) ? parseInt( newObj.OnlyFinanceGroupID ) : 0;
				
				newObj.finInvoiceVendorDictionaryID = ( newObj.finInvoiceVendorDictionaryID ) ? newObj.finInvoiceVendorDictionaryID : null;
				newObj.finInvBusIdNumderFieldID = ( newObj.finInvBusIdNumderFieldID ) ? newObj.finInvBusIdNumderFieldID : null;
				
				newObj.AssignmentAttributeID = ( newObj.AssignmentAttributeID ) ? newObj.AssignmentAttributeID : null;
				newObj.InvoicesTypeAttributeID = ( newObj.InvoicesTypeAttributeID ) ? newObj.InvoicesTypeAttributeID : null;
				newObj.InvoicesTypeMaterialValue = ( newObj.InvoicesTypeMaterialValue ) ? newObj.InvoicesTypeMaterialValue : null;
				newObj.InvoicesTypeServiceValue = ( newObj.InvoicesTypeServiceValue ) ? newObj.InvoicesTypeServiceValue : null;
				newObj.XMLTagForInvoiceType = ( newObj.XMLTagForInvoiceType ) ? newObj.XMLTagForInvoiceType :'';
				newObj.CompanyNameAttributeID = ( newObj.CompanyNameAttributeID ) ? parseInt( newObj.CompanyNameAttributeID ) : 0;
				newObj.CommentAttributeID = ( newObj.CommentAttributeID ) ? parseInt( newObj.CommentAttributeID ) : 0;
				newObj.VendorCodeAttributeID = ( newObj.VendorCodeAttributeID ) ? parseInt( newObj.VendorCodeAttributeID ) : 0;
				newObj.FIAttributeID = ( newObj.FIAttributeID ) ? parseInt( newObj.FIAttributeID ) : 0;
				newObj.AOADNNumberAttributeID = ( newObj.AOADNNumberAttributeID ) ? parseInt( newObj.AOADNNumberAttributeID ) : 0;
				newObj.ReferenceAttributeID = ( newObj.ReferenceAttributeID ) ? parseInt( newObj.ReferenceAttributeID ) : 0;
				newObj.DueDateAttributeID = ( newObj.DueDateAttributeID ) ? parseInt( newObj.DueDateAttributeID ) : 0;
				newObj.DepartamentPerformerAttributeID = ( newObj.DepartamentPerformerAttributeID ) ? parseInt( newObj.DepartamentPerformerAttributeID ) : 0;
				newObj.PriorityAttributeID = ( newObj.PriorityAttributeID ) ? parseInt( newObj.PriorityAttributeID ) : 0;
				
				newObj.ClearingDateAttributeID = ( newObj.ClearingDateAttributeID ) ? parseInt( newObj.ClearingDateAttributeID ) : 0;
				newObj.DocumentArchivedAttributeID = ( newObj.DocumentArchivedAttributeID ) ? parseInt( newObj.DocumentArchivedAttributeID ) : 0;
				newObj.TransferDateToUDAttributeID = ( newObj.TransferDateToUDAttributeID ) ? parseInt( newObj.TransferDateToUDAttributeID ) : 0;
				newObj.TransferDateFromUDAttributeID = ( newObj.TransferDateFromUDAttributeID ) ? parseInt( newObj.TransferDateFromUDAttributeID ) : 0;
				newObj.TransferDateToTreasuryAttributeID = ( newObj.TransferDateToTreasuryAttributeID ) ? parseInt( newObj.TransferDateToTreasuryAttributeID ) : 0;
				*/
				newObj.CurrencyAttributeID = ( newObj.CurrencyAttributeID ) ? parseInt( newObj.CurrencyAttributeID ) : 0;
				newObj.EDPMSupplierNumberingID = ( newObj.EDPMSupplierNumberingID ) ? parseInt( newObj.EDPMSupplierNumberingID ) : 0;
				newObj.EDPM_KPONumberingID = ( newObj.EDPM_KPONumberingID ) ? parseInt( newObj.EDPM_KPONumberingID ) : 0;
				
				newObj.RTVRecipCatID = ( newObj.RTVRecipCatID ) ? parseInt( newObj.RTVRecipCatID ) : 0;
			/*	
				newObj.StatusAttributeID = ( newObj.StatusAttributeID ) ? parseInt( newObj.StatusAttributeID ) : 0;
				newObj.IsOffsetAttributeID = ( newObj.IsOffsetAttributeID ) ? parseInt(newObj.IsOffsetAttributeID ) : 0;
				newObj.PostingYearAttributeID = ( newObj.PostingYearAttributeID ) ? parseInt( newObj.PostingYearAttributeID ) : 0;
				newObj.DepartmentCodeAttributeID = ( newObj.DepartmentCodeAttributeID ) ? parseInt( newObj.DepartmentCodeAttributeID ) : 0;
				newObj.IsInvoiceAttributeID = ( newObj.IsInvoiceAttributeID ) ? parseInt( newObj.IsInvoiceAttributeID ) : 0;
				newObj.StatusNewInvoice = ( newObj.StatusNewInvoice ) ? parseInt( newObj.StatusNewInvoice ) : 0;
				newObj.StatusMoAchecked = ( newObj.StatusMoAchecked ) ? parseInt( newObj.StatusMoAchecked ) : 0;
				newObj.StatusForApproval = ( newObj.StatusForApproval ) ? parseInt( newObj.StatusForApproval ) : 0;
				newObj.StatusForPosting = ( newObj.StatusForPosting ) ? parseInt( newObj.StatusForPosting ) : 0;
				newObj.StatusAddSupporting = ( newObj.StatusAddSupporting ) ? parseInt( newObj.StatusAddSupporting ) : 0;
				newObj.StatusToTreasury = ( newObj.StatusToTreasury ) ? parseInt( newObj.StatusToTreasury ) : 0;
				newObj.StatusToArchive = ( newObj.StatusToArchive ) ? parseInt( newObj.StatusToArchive ) : 0;
				newObj.StatusToRecieved = ( newObj.StatusToRecieved ) ? parseInt( newObj.StatusToRecieved ) : 0;
				newObj.StatusFromUser = ( newObj.StatusFromUser ) ? parseInt( newObj.StatusFromUser ) : 0;
				newObj.StatusToAPM = ( newObj.StatusToAPM ) ? parseInt( newObj.StatusToAPM ) : 0;
				newObj.StatusProblemInvoice = ( newObj.StatusProblemInvoice ) ? parseInt( newObj.StatusProblemInvoice ) : 0;
				newObj.StatusReturnedForCorrection = ( newObj.StatusReturnedForCorrection ) ? parseInt( newObj.StatusReturnedForCorrection ) : 0;
				newObj.StatusReturnToAP = ( newObj.StatusReturnToAP ) ? parseInt( newObj.StatusReturnToAP ) : 0;
				newObj.StatusReturnToRegistrator = ( newObj.StatusReturnToRegistrator ) ? parseInt( newObj.StatusReturnToRegistrator ) : 0;
				newObj.StatusInProcess = ( newObj.StatusInProcess ) ? parseInt( newObj.StatusInProcess ) : 0;
				
				newObj.FinanceInvoicesClassificationID = ( newObj.FinanceInvoicesClassificationID ) ? parseInt( newObj.FinanceInvoicesClassificationID ) : 0;
				
				newObj.FinanceCompoundInvoicesClassificationID = ( newObj.FinanceCompoundInvoicesClassificationID ) ? parseInt( newObj.FinanceCompoundInvoicesClassificationID ) : 0;
				newObj.FinanceInvoicesDepClassificationID = ( newObj.FinanceInvoicesDepClassificationID ) ? parseInt( newObj.FinanceInvoicesDepClassificationID ) : 0;
			*/	
				for( i = 0; i < newObj.mapRows.length; i++ ){
					if( newObj.mapRows[i].TagName || newObj.mapRows[i].ValueTagName || newObj.mapRows[i].AlternativeValueTagName
						|| newObj.mapRows[i].AttrID || newObj.mapRows[i].DictID 
						|| newObj.mapRows[i].DictFieldID 
					) {
						newObj.mapRows[i].AttrID = ( newObj.mapRows[i].AttrID ) ? parseInt( newObj.mapRows[i].AttrID ) : 0;
						newObj.mapRows[i].DictID = ( newObj.mapRows[i].DictID ) ? parseInt( newObj.mapRows[i].DictID ) : 0;
						newObj.mapRows[i].DictFieldID = ( newObj.mapRows[i].DictFieldID ) ? parseInt( newObj.mapRows[i].DictFieldID ) : 0;
						
						if( newObj.mapRows[ i ][ '$$hashKey' ] ) {
							delete newObj.mapRows[ i ][ '$$hashKey' ];
						}
						if( newObj.mapRows[ i ][ 'DictFieldsData' ] ) {
							delete newObj.mapRows[ i ][ 'DictFieldsData' ];
						}
					} else {
						newObj.mapRows.splice( i, 1 );
					}
				}
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpotransext.saveSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
						return null;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function() { $scope.$apply(); } );
				} )
			}
		},
		
		addAttrMapRow : function() {
			$scope.settings.mapRows.push( {
					"TagName":"",
					"ValueTagName":"",
					"DictID":null,
					"DictFieldID":null
				}
			);
			setTimeout( function(){
				$scope.$apply();
			} );
		},
		
		delAttrMapRow : function( key ) {
			var row = _.remove( $scope.settings.mapRows, { "$$hashKey":key } );
			setTimeout( function(){ 
				$scope.$apply();
			} );
		},

	/*	changeFinInvCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.FinanceInvoicesCategoryID )
			.then( function( res ){
				$scope.invoiceCatattrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
	*/	
		changeAttribute : function( rowkey ) {
			var row;
			if( rowkey ) {
				row = _.find( $scope.settings.mapRows, { "$$hashKey": rowkey } );
			}
			if( row ) {
				row.AttrType = 0;
				for( attr of $scope.invoiceCatattrsData ) {
					if( attr.ID == row.AttrID ) {
						row.AttrType = attr.Type;
						break;
					}
				}
			}
		},
		
		changeDictionary : function( dictID, key, rowkey ) {
			var row;
			if( rowkey ) {
				row = _.find( $scope.settings.mapRows, { "$$hashKey": rowkey } );
			}
			if( row ) {
				$scope.modalScope.loading( "Please, wait." );
				var rowDictID = row.DictID;
				return $scope.getDictionaryFields( rowDictID )
				.then( function( res ) {
					row.DictFieldsData = res;
					$scope.modalScope.close();
				} )	
				.caught( function( err ) {
					setTimeout( function() { 
						$scope.modalScope.alert( "Error", err.message );
					} );
				} )
			} else {
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getDictionaryFields( dictID )
				.then( function( res ){
					$scope[ key ] = res;
					$timeout(function() {
						$scope.$apply();
					});
					$scope.modalScope.close();
				} )	
				.caught( function( err ) {
					setTimeout( function() { 
						$scope.modalScope.alert( "Error", err.message );
					} );
				} )
			}
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		initData : function() {
			$scope.settings = gvars.settings;
			if( !$scope.settings.mapRows ){
				$scope.settings.mapRows = [];
			}
			
			if( Object.keys( $scope.settings ).length == 0 ){
				return true;
			}
	/*		
			$scope.settings.xmlTemplateParentID = ( $scope.settings.xmlTemplateParentID ) ? $scope.settings.xmlTemplateParentID : null;
			$scope.settings.xmlTemplateParentName = ( $scope.settings.xmlTemplateParentName ) ? $scope.settings.xmlTemplateParentName : '';
			
			$scope.settings.invAccountantsParentID = ( $scope.settings.invAccountantsParentID ) ? parseInt( $scope.settings.invAccountantsParentID ) : 0;
			$scope.settings.invAccountantsParentName = ( $scope.settings.invAccountantsParentName ) ? $scope.settings.invAccountantsParentName :'';
			
			$scope.settings.invGeneralAccountantsParentID = ( $scope.settings.invGeneralAccountantsParentID ) ? parseInt( $scope.settings.invGeneralAccountantsParentID ) : 0;
			$scope.settings.invGeneralAccountantsParentName = ( $scope.settings.invGeneralAccountantsParentName ) ? $scope.settings.invGeneralAccountantsParentName :'';
			
			$scope.settings.invDepartmentsParentID = ( $scope.settings.invDepartmentsParentID ) ? parseInt( $scope.settings.invDepartmentsParentID ) : 0;
			$scope.settings.invDepartmentsParentName = ( $scope.settings.invDepartmentsParentName ) ? $scope.settings.invDepartmentsParentName :'';
			
			$scope.settings.invRegistratorsParentID = ( $scope.settings.invRegistratorsParentID ) ? parseInt( $scope.settings.invRegistratorsParentID ) : 0;
			$scope.settings.invRegistratorsParentName = ( $scope.settings.invRegistratorsParentName ) ? $scope.settings.invRegistratorsParentName :'';
			
			$scope.settings.invSHParentID = ( $scope.settings.invSHParentID ) ? parseInt( $scope.settings.invSHParentID ) : 0;
			$scope.settings.invSHParentName = ( $scope.settings.invSHParentName ) ? $scope.settings.invSHParentName :'';
			
			$scope.settings.invAPMParentID = ( $scope.settings.invAPMParentID ) ? parseInt( $scope.settings.invAPMParentID ) : 0;
			$scope.settings.invAPMParentName = ( $scope.settings.invAPMParentName ) ? $scope.settings.invAPMParentName :'';
			
			$scope.settings.invTreasureParentID = ( $scope.settings.invTreasureParentID ) ? parseInt( $scope.settings.invTreasureParentID ) : 0;
			$scope.settings.invTreasureParentName = ( $scope.settings.invTreasureParentName ) ? $scope.settings.invTreasureParentName :'';
			
			$scope.settings.invArchiveParentID = ( $scope.settings.invArchiveParentID ) ? parseInt( $scope.settings.invArchiveParentID ) : 0;
			$scope.settings.invArchiveParentName = ( $scope.settings.invArchiveParentName ) ? $scope.settings.invArchiveParentName :'';
			
			$scope.settings.invParentID = ( $scope.settings.invParentID ) ? parseInt( $scope.settings.invParentID ) : 0;
			$scope.settings.invParentName = ( $scope.settings.invParentName ) ? $scope.settings.invParentName :'';
			
			$scope.settings.invMrrQueryID = ( $scope.settings.invMrrQueryID ) ? parseInt( $scope.settings.invMrrQueryID ) : 0;
			$scope.settings.invMrrQueryName = ( $scope.settings.invMrrQueryName ) ? $scope.settings.invMrrQueryName :'';
			
			$scope.settings.UrgentUploadFolderID = ( $scope.settings.UrgentUploadFolderID ) ? parseInt( $scope.settings.UrgentUploadFolderID ) : 0;
			$scope.settings.UrgentUploadFolderName = ( $scope.settings.UrgentUploadFolderName ) ? $scope.settings.UrgentUploadFolderName :'';
			
			$scope.settings.invArchiveReceivedParentID = ( $scope.settings.invArchiveReceivedParentID ) ? parseInt( $scope.settings.invArchiveReceivedParentID ) : 0;
			$scope.settings.invArchiveReceivedParentName = ( $scope.settings.invArchiveReceivedParentName ) ? $scope.settings.invArchiveReceivedParentName :'';
			
			$scope.settings.accountantGroupID = ( $scope.settings.accountantGroupID ) ? parseInt( $scope.settings.accountantGroupID ) : 0;
			$scope.settings.accountantGroupName = ( $scope.settings.accountantGroupName ) ? $scope.settings.accountantGroupName : '';
			
			$scope.settings.seniorAccountantsGroupID = ( $scope.settings.seniorAccountantsGroupID ) ? parseInt( $scope.settings.seniorAccountantsGroupID ) : 0;
			$scope.settings.seniorAccountantsGroupName = ( $scope.settings.seniorAccountantsGroupName ) ? $scope.settings.seniorAccountantsGroupName : '';
			
			$scope.settings.SHGroupID = ( $scope.settings.SHGroupID ) ? parseInt( $scope.settings.SHGroupID ) : 0;
			$scope.settings.SHGroupName = ( $scope.settings.SHGroupName ) ? $scope.settings.SHGroupName : '';
			
			$scope.settings.registratorsGroupID = ( $scope.settings.registratorsGroupID ) ? parseInt( $scope.settings.registratorsGroupID ) : 0;
			$scope.settings.registratorsGroupName = ( $scope.settings.registratorsGroupName ) ? $scope.settings.registratorsGroupName : '';
			
			$scope.settings.archiveGroupID = ( $scope.settings.archiveGroupID ) ? parseInt( $scope.settings.archiveGroupID ) : 0;
			$scope.settings.treasuryGroupID = ( $scope.settings.treasuryGroupID ) ? parseInt( $scope.settings.treasuryGroupID ) : 0;
			$scope.settings.financeGroupID = ( $scope.settings.financeGroupID ) ? parseInt( $scope.settings.financeGroupID ) : 0;
			$scope.settings.stampingGroupID = ( $scope.settings.stampingGroupID ) ? parseInt( $scope.settings.stampingGroupID ) : 0;
			$scope.settings.APGroupID = ( $scope.settings.APGroupID ) ? parseInt( $scope.settings.APGroupID ) : 0;
			$scope.settings.OnlyFinanceGroupID = ( $scope.settings.OnlyFinanceGroupID ) ? parseInt( $scope.settings.OnlyFinanceGroupID ) : 0;
			
			$scope.settings.archiveGroupName = ( $scope.settings.archiveGroupName ) ? $scope.settings.archiveGroupName : '';
			$scope.settings.treasuryGroupName = ( $scope.settings.treasuryGroupName ) ? $scope.settings.treasuryGroupName : '';
			$scope.settings.financeGroupName = ( $scope.settings.financeGroupName ) ? $scope.settings.financeGroupName : '';
			$scope.settings.stampingGroupName = ( $scope.settings.stampingGroupName ) ? $scope.settings.stampingGroupName : '';
			$scope.settings.APGroupName = ( $scope.settings.APGroupName ) ? $scope.settings.APGroupName : '';
			$scope.settings.OnlyFinanceGroupName = ( $scope.settings.OnlyFinanceGroupName ) ? $scope.settings.OnlyFinanceGroupName : '';
			
			$scope.settings.FinanceInvoicesCategoryID = ( $scope.settings.FinanceInvoicesCategoryID ) ? $scope.settings.FinanceInvoicesCategoryID : null;
			$scope.settings.ESFRegNumAttributeID = ( $scope.settings.ESFRegNumAttributeID ) ? parseInt( $scope.settings.ESFRegNumAttributeID ) : 0;
			$scope.settings.AccountantAttributeID = ( $scope.settings.AccountantAttributeID ) ? $scope.settings.AccountantAttributeID : null;
			$scope.settings.SeniorAccountantAttributeID = ( $scope.settings.SeniorAccountantAttributeID ) ? parseInt( $scope.settings.SeniorAccountantAttributeID ) : 0;
			$scope.settings.SectionHeadAttributeID = ( $scope.settings.SectionHeadAttributeID ) ? parseInt( $scope.settings.SectionHeadAttributeID ) : 0;
			$scope.settings.CommentAttributeID = ( $scope.settings.CommentAttributeID ) ? parseInt( $scope.settings.CommentAttributeID ) : 0;
			$scope.settings.IsOffsetAttributeID = ( $scope.settings.IsOffsetAttributeID ) ? parseInt( $scope.settings.IsOffsetAttributeID ) : 0;
			
			$scope.settings.finInvoiceVendorDictionaryID = ( $scope.settings.finInvoiceVendorDictionaryID ) ? $scope.settings.finInvoiceVendorDictionaryID : null;
			
			$scope.settings.finInvBusIdNumderFieldID = ( $scope.settings.finInvBusIdNumderFieldID ) ? $scope.settings.finInvBusIdNumderFieldID : null;
			
			$scope.settings.AssignmentAttributeID = ( $scope.settings.AssignmentAttributeID ) ? $scope.settings.AssignmentAttributeID : null;
			$scope.settings.InvoicesTypeAttributeID = ( $scope.settings.InvoicesTypeAttributeID ) ? $scope.settings.InvoicesTypeAttributeID : null;
			$scope.settings.InvoicesTypeMaterialValue = ( $scope.settings.InvoicesTypeMaterialValue ) ? $scope.settings.InvoicesTypeMaterialValue : null;
			$scope.settings.InvoicesTypeServiceValue = ( $scope.settings.InvoicesTypeServiceValue ) ? $scope.settings.InvoicesTypeServiceValue : null;
			$scope.settings.XMLTagForInvoiceType = ( $scope.settings.XMLTagForInvoiceType ) ? $scope.settings.XMLTagForInvoiceType :'';
			$scope.settings.CompanyNameAttributeID = ( $scope.settings.CompanyNameAttributeID ) ? parseInt( $scope.settings.CompanyNameAttributeID ) : 0;
			$scope.settings.AOADNNumberAttributeID = ( $scope.settings.AOADNNumberAttributeID ) ? parseInt( $scope.settings.AOADNNumberAttributeID ) : 0;
			$scope.settings.VendorCodeAttributeID = ( $scope.settings.VendorCodeAttributeID ) ? parseInt( $scope.settings.VendorCodeAttributeID ) : 0;
			$scope.settings.FIAttributeID = ( $scope.settings.FIAttributeID ) ? parseInt( $scope.settings.FIAttributeID ) : 0;
			$scope.settings.ReferenceAttributeID = ( $scope.settings.ReferenceAttributeID ) ? parseInt( $scope.settings.ReferenceAttributeID ) : 0;
			$scope.settings.DueDateAttributeID = ( $scope.settings.DueDateAttributeID ) ? parseInt( $scope.settings.DueDateAttributeID ) : 0;
			$scope.settings.DepartamentPerformerAttributeID = ( $scope.settings.DepartamentPerformerAttributeID ) ? parseInt( $scope.settings.DepartamentPerformerAttributeID ) : 0;
			$scope.settings.PriorityAttributeID = ( $scope.settings.PriorityAttributeID ) ? parseInt( $scope.settings.PriorityAttributeID ) : 0;
			
			$scope.settings.ClearingDateAttributeID = ( $scope.settings.ClearingDateAttributeID ) ? parseInt( $scope.settings.ClearingDateAttributeID ) : 0;
			$scope.settings.DocumentArchivedAttributeID = ( $scope.settings.DocumentArchivedAttributeID ) ? parseInt( $scope.settings.DocumentArchivedAttributeID ) : 0;
			$scope.settings.TransferDateToUDAttributeID = ( $scope.settings.TransferDateToUDAttributeID ) ? parseInt( $scope.settings.TransferDateToUDAttributeID ) : 0;
			$scope.settings.TransferDateFromUDAttributeID = ( $scope.settings.TransferDateFromUDAttributeID ) ? parseInt( $scope.settings.TransferDateFromUDAttributeID ) : 0;
			$scope.settings.TransferDateToTreasuryAttributeID = ( $scope.settings.TransferDateToTreasuryAttributeID ) ? parseInt( $scope.settings.TransferDateToTreasuryAttributeID ) : 0;
			
			$scope.settings.CurrencyAttributeID = ( $scope.settings.CurrencyAttributeID ) ? parseInt( $scope.settings.CurrencyAttributeID ) : 0;
			$scope.settings.StatusAttributeID = ( $scope.settings.StatusAttributeID ) ? parseInt( $scope.settings.StatusAttributeID ) : 0;
			$scope.settings.PostingYearAttributeID = ( $scope.settings.PostingYearAttributeID ) ? parseInt( $scope.settings.PostingYearAttributeID ) : 0;
			$scope.settings.DepartmentCodeAttributeID = ( $scope.settings.DepartmentCodeAttributeID ) ? parseInt( $scope.settings.DepartmentCodeAttributeID ) : 0;
			$scope.settings.IsInvoiceAttributeID = ( $scope.settings.IsInvoiceAttributeID ) ? parseInt( $scope.settings.IsInvoiceAttributeID ) : 0;
			$scope.settings.StatusForPosting = ( $scope.settings.StatusForPosting ) ? parseInt( $scope.settings.StatusForPosting ) : 0;
			$scope.settings.StatusAddSupporting = ( $scope.settings.StatusAddSupporting ) ? parseInt( $scope.settings.StatusAddSupporting ) : 0;
			$scope.settings.StatusToTreasury = ( $scope.settings.StatusToTreasury ) ? parseInt( $scope.settings.StatusToTreasury ) : 0;
			$scope.settings.StatusToArchive = ( $scope.settings.StatusToArchive ) ? parseInt( $scope.settings.StatusToArchive ) : 0;
			$scope.settings.StatusToRecieved = ( $scope.settings.StatusToRecieved ) ? parseInt( $scope.settings.StatusToRecieved ) : 0;
			$scope.settings.StatusNewInvoice = ( $scope.settings.StatusNewInvoice ) ? parseInt( $scope.settings.StatusNewInvoice ) : 0;
			$scope.settings.StatusMoAchecked = ( $scope.settings.StatusMoAchecked ) ? parseInt( $scope.settings.StatusMoAchecked ) : 0;
			$scope.settings.StatusForApproval = ( $scope.settings.StatusForApproval ) ? parseInt( $scope.settings.StatusForApproval ) : 0;
			$scope.settings.StatusFromUser = ( $scope.settings.StatusFromUser ) ? parseInt( $scope.settings.StatusFromUser ) : 0;
			$scope.settings.StatusToAPM = ( $scope.settings.StatusToAPM ) ? parseInt( $scope.settings.StatusToAPM ) : 0;
			$scope.settings.StatusProblemInvoice = ( $scope.settings.StatusProblemInvoice ) ? parseInt( $scope.settings.StatusProblemInvoice ) : 0;
			$scope.settings.StatusReturnedForCorrection = ( $scope.settings.StatusReturnedForCorrection ) ? parseInt( $scope.settings.StatusReturnedForCorrection ) : 0;
			$scope.settings.StatusReturnToAP = ( $scope.settings.StatusReturnToAP ) ? parseInt( $scope.settings.StatusReturnToAP ) : 0;
			$scope.settings.StatusReturnToRegistrator = ( $scope.settings.StatusReturnToRegistrator ) ? parseInt( $scope.settings.StatusReturnToRegistrator ) : 0;
			$scope.settings.StatusInProcess = ( $scope.settings.StatusInProcess ) ? parseInt( $scope.settings.StatusInProcess ) : 0;
			
			$scope.settings.FinanceInvoicesClassificationID = ( $scope.settings.FinanceInvoicesClassificationID ) ? parseInt( $scope.settings.FinanceInvoicesClassificationID ) : 0;
			$scope.settings.FinanceCompoundInvoicesClassificationID = ( $scope.settings.FinanceCompoundInvoicesClassificationID ) ? parseInt( $scope.settings.FinanceCompoundInvoicesClassificationID ) : 0;
			$scope.settings.FinanceInvoicesDepClassificationID = ( $scope.settings.FinanceInvoicesDepClassificationID ) ? parseInt( $scope.settings.FinanceInvoicesDepClassificationID ) : 0;
	*/
			$scope.settings.CurrencyAttributeID = ( $scope.settings.CurrencyAttributeID ) ? parseInt( $scope.settings.CurrencyAttributeID ) : 0;
			$scope.settings.EDPMSupplierNumberingID = ( $scope.settings.EDPMSupplierNumberingID ) ? $scope.settings.EDPMSupplierNumberingID : null;
			$scope.settings.EDPM_KPONumberingID = ( $scope.settings.EDPM_KPONumberingID ) ? $scope.settings.EDPM_KPONumberingID : null;
			
			$scope.settings.RTVRecipCatID = ( $scope.settings.RTVRecipCatID ) ? $scope.settings.RTVRecipCatID : null;
			
			$scope.modalScope.loading( "Please, wait." );
			return Promise.all( [	$scope.getCategoryAttr( $scope.settings.EDPMSupplierNumberingID ),
									$scope.getCategoryAttr( $scope.settings.EDPM_KPONumberingID ),
									$scope.getDictionaryFields( $scope.settings.finInvoiceVendorDictionaryID ), 
									$scope.getCategoryAttr( $scope.settings.RTVRecipCatID ) ] )
			.spread( function( catsSupplier, catsKPO, finInvDictFields, catsRTVRecip ){
				
				$scope.SupplierCatattrsData = catsSupplier;
				$scope.KPOCatattrsData = catsKPO;
				$scope.finInvoiceVendorDictionaryFields = finInvDictFields;
				$scope.RTVRecipCatattrsData = catsRTVRecip;
				return Promise.map( $scope.settings.mapRows, function( row ) {
					if( row.DictID ) {
						return $scope.getDictionaryFields( row.DictID )
						.then( function( resAttrs ){
							row.DictFieldsData = resAttrs;
						} )
					} else {
						return true
					}
				} )
				.then( function(){
					$scope.modalScope.close();
					return true;
				} )
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
			
			setTimeout( function() { $scope.$apply(); } );
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )