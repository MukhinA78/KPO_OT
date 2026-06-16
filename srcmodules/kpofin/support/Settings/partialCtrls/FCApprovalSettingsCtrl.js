app.controller( 'FCApprovalSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['FCApprovalSettingsCtrl'] = $scope;
	app.controllers['FCApprovalSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsClassifications: gvars.existsClassifications,
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		selectOtObject : function( pref, subtype, key, description ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope );
		},
		changeFinMemoCategory : function(){
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.FinanceMemoCategoryID )
			.then( function( res ){
				$scope.memoCatattrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		prepareData: function( obj ) {
			obj.folderNameForDepartmentFCAMemorandum = ( obj.folderNameForDepartmentFCAMemorandum ) ? obj.folderNameForDepartmentFCAMemorandum :'';
			obj.FinanceMemoCategoryID = ( obj.FinanceMemoCategoryID ) ? obj.FinanceMemoCategoryID : null;
			obj.MemoTemplateID = ( obj.MemoTemplateID ) ? parseInt( obj.MemoTemplateID ) : 0;
			obj.MemoTemplateName = ( obj.MemoTemplateName ) ? obj.MemoTemplateName :'';
			obj.FCApproveMapID = ( obj.FCApproveMapID ) ? obj.FCApproveMapID : null;
			obj.FinanceFCMemorandumClassificationID = ( obj.FinanceFCMemorandumClassificationID ) ? obj.FinanceFCMemorandumClassificationID : null;
			obj.impPrintServiceURL = ( obj.impPrintServiceURL ) ? obj.impPrintServiceURL :'';
			obj.pngPrintServiceURL = ( obj.pngPrintServiceURL ) ? obj.pngPrintServiceURL :'';
			obj.splitParsePdfServiceURL = ( obj.splitParsePdfServiceURL ) ? obj.splitParsePdfServiceURL :'';
			obj.DocTypeAttributeID = ( obj.DocTypeAttributeID ) ? obj.DocTypeAttributeID : null;
			obj.CatTypeAttributeID = ( obj.CatTypeAttributeID ) ? obj.CatTypeAttributeID : null;
			obj.fcGroupID = ( obj.fcGroupID ) ? parseInt( obj.fcGroupID ) : null;
			obj.fcGroupName = ( obj.fcGroupName ) ? obj.fcGroupName :'';
			return obj
		},
		saveSettings : function(){
			if( $scope.settings ) {
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.saveFCApprovalSettings",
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
		
		initData : function() {
			
			$scope.settings = gvars.FCApprovalSettings;
			
			if( Object.keys( $scope.settings ).length == 0 ) {
				return true;
			}
			
			$scope.settings = $scope.prepareData( $scope.settings );
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.all( [	$scope.getCategoryAttr( $scope.settings.FinanceMemoCategoryID ) ] )
			.spread( function( cats ){
				
				$scope.memoCatattrsData = cats;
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