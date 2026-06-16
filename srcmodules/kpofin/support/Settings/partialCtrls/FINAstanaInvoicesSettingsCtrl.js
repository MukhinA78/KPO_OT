app.controller( 'FINAstanaInvoicesSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['FINAstanaInvoicesSettingsCtrl'] = $scope;
	app.controllers['FINAstanaInvoicesSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsDictionaries : gvars.existsDictionaries,
		existsInvoiceTypes : gvars.existsInvoiceTypes,
		existsClassifications: gvars.existsClassifications,
		allAstInvoiceStatuses: gvars.allAstInvoiceStatuses,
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
		prepareData: function( obj ) {
			obj.StatusToAccountants = ( obj.StatusToAccountants ) ? parseInt( obj.StatusToAccountants ) : 0;
			obj.StatusNewInvoice = ( obj.StatusNewInvoice ) ? parseInt( obj.StatusNewInvoice ) : 0;
			obj.StatusToArchive = ( obj.StatusToArchive ) ? parseInt( obj.StatusToArchive ) : 0;
			obj.StatusToTreasury = ( obj.StatusToTreasury ) ? parseInt( obj.StatusToTreasury ) : 0;
			obj.StatusToCostController = ( obj.StatusToCostController ) ? parseInt( obj.StatusToCostController ) : 0;
			obj.PostingYearAttributeID = ( obj.PostingYearAttributeID ) ? parseInt( obj.PostingYearAttributeID ) : 0;
			obj.StatusAttributeID = ( obj.StatusAttributeID ) ? parseInt( obj.StatusAttributeID ) : 0;
			obj.FIAttributeID = ( obj.FIAttributeID ) ? parseInt( obj.FIAttributeID ) : 0;
			obj.PostingYearAttributeID = ( obj.PostingYearAttributeID ) ? parseInt( obj.PostingYearAttributeID ) : 0;
			
			obj.ESFRegNumAttributeID = ( obj.ESFRegNumAttributeID ) ? parseInt( obj.ESFRegNumAttributeID ) : 0;
			obj.ReferenceAttributeID = ( obj.ReferenceAttributeID ) ? parseInt( obj.ReferenceAttributeID ) : 0;
			obj.CurrencyAttributeID = ( obj.CurrencyAttributeID ) ? parseInt( obj.CurrencyAttributeID ) : 0;
			obj.AssignmentAttributeID = ( obj.AssignmentAttributeID ) ? parseInt( obj.AssignmentAttributeID ) : 0;
			obj.VendorCodeAttributeID = ( obj.VendorCodeAttributeID ) ? parseInt( obj.VendorCodeAttributeID ) : 0;
			obj.DueDateAttributeID = ( obj.DueDateAttributeID ) ? parseInt( obj.DueDateAttributeID ) : 0;
			
			obj.TransferDateToTreasuryAttributeID = ( obj.TransferDateToTreasuryAttributeID ) ? parseInt( obj.TransferDateToTreasuryAttributeID ) : 0;
			obj.DocumentArchivedAttributeID = ( obj.DocumentArchivedAttributeID ) ? parseInt( obj.DocumentArchivedAttributeID ) : 0;
			
			obj.AstanaAccountantsFolderID = ( obj.AstanaAccountantsFolderID ) ? parseInt( obj.AstanaAccountantsFolderID ) : 0;
			obj.AstanaAccountantsFolderName = ( obj.AstanaAccountantsFolderName ) ? obj.AstanaAccountantsFolderName :'';
			obj.AstanaCostControllerFolderID = ( obj.AstanaCostControllerFolderID ) ? parseInt( obj.AstanaCostControllerFolderID ) : 0;
			obj.AstanaCostControllerFolderName = ( obj.AstanaCostControllerFolderName ) ? obj.AstanaCostControllerFolderName :'';
			obj.AstanaTreasuryFolderID = ( obj.AstanaTreasuryFolderID ) ? parseInt( obj.AstanaTreasuryFolderID ) : 0;
			obj.AstanaTreasuryFolderName = ( obj.AstanaTreasuryFolderName ) ? obj.AstanaTreasuryFolderName :'';
			obj.AstanaArchiveFolderID = ( obj.AstanaArchiveFolderID ) ? parseInt( obj.AstanaArchiveFolderID ) : 0;
			obj.AstanaArchiveFolderName = ( obj.AstanaArchiveFolderName ) ? obj.AstanaArchiveFolderName :'';
			obj.FinanceAstanaInvoicesClassificationID = ( obj.FinanceAstanaInvoicesClassificationID ) ? parseInt( obj.FinanceAstanaInvoicesClassificationID ) : 0;
			obj.FinanceAstCompoundInvoicesClassificationID = ( obj.FinanceAstCompoundInvoicesClassificationID ) ? parseInt( obj.FinanceAstCompoundInvoicesClassificationID ) : 0;
			obj.AstanaNewInvFolderID = ( obj.AstanaNewInvFolderID ) ? parseInt( obj.AstanaNewInvFolderID ) : 0;
			obj.AstanaNewInvFolderName = ( obj.AstanaNewInvFolderName ) ? obj.AstanaNewInvFolderName :'';
			obj.AstanaInvRootFolderID = ( obj.AstanaInvRootFolderID ) ? parseInt( obj.AstanaInvRootFolderID ) : 0;
			obj.AstanaInvRootFolderName = ( obj.AstanaInvRootFolderName ) ? obj.AstanaInvRootFolderName :'';
			obj.AstanaFinanceInvoicesCategoryID = ( obj.AstanaFinanceInvoicesCategoryID ) ? parseInt( obj.AstanaFinanceInvoicesCategoryID ) : 0;
			return obj
		},
		saveSettings : function(){
			if( $scope.settings ) {
				var item,i;
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.saveAstanaInvoicesSettings",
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
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		changeAstFinInvCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.AstanaFinanceInvoicesCategoryID )
			.then( function( res ){
				$scope.astInvoiceCatattrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		
		initData : function() {
			
			$scope.settings = gvars.astanaInvoicesSettings;
			
			if( Object.keys( $scope.settings ).length == 0 ) {
				return true;
			}
			
			$scope.settings = $scope.prepareData( $scope.settings );
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.all( [	$scope.getCategoryAttr( $scope.settings.AstanaFinanceInvoicesCategoryID ) ] )
			.spread( function( cats ){
				
				$scope.astInvoiceCatattrsData = cats;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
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