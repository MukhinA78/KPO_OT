app.controller( 'ConstantsSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['ConstantsSettingsCtrl'] = $scope;
	app.controllers['ConstantsSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsDictionaries : gvars.existsDictionaries,
		existsInvoiceTypes : gvars.existsInvoiceTypes,
		existsClassifications: gvars.existsClassifications,
		settings : { mapRows:[] },
		wPopUpWindow : null,
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectUser : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectUser( key, inArray, varName, $scope )
		},
		
		selectOtObject : function( pref, subtype, key, description ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope );
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		prepareData: function( obj ) {
			obj.fArchiveGroupID = ( obj.fArchiveGroupID ) ? parseInt( obj.fArchiveGroupID ) : 0;
			obj.fScGroupID = ( obj.fScGroupID ) ? parseInt( obj.fScGroupID ) : 0;
			obj.fSCSHGroupID = ( obj.fSCSHGroupID ) ? parseInt( obj.fSCSHGroupID ) : 0;
			obj.fICUserID = ( obj.fICUserID ) ? parseInt( obj.fICUserID ) : 0;
			obj.fWarehouseCategoryId = ( obj.fWarehouseCategoryId ) ? parseInt( obj.fWarehouseCategoryId ) : 0;
			obj.fWarehouseCategoryIdNew = ( obj.fWarehouseCategoryIdNew ) ? parseInt( obj.fWarehouseCategoryIdNew ) : 0;
			obj.fSequenceNumberAttributeID = ( obj.fSequenceNumberAttributeID ) ? obj.fSequenceNumberAttributeID : 0;
			obj.fDocumentTypeAttributeID = ( obj.fDocumentTypeAttributeID ) ? obj.fDocumentTypeAttributeID : 0;
			obj.fSequenceNumberBufferAttributeID = ( obj.fSequenceNumberBufferAttributeID ) ? obj.fSequenceNumberBufferAttributeID : 0;
			return obj
		},
		
		saveSettings : function(){
			var newObj = $.extend( true, {}, $scope.settings );
			newObj = $scope.prepareData( newObj );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"		:	"warhouseadmin.saveConstantsSettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "", "Data successfully saved.", "message");
				} else {
					if( res.errMsg ) {
						throw new Error( res.errMsg );
					}
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		initData : function() {
			$scope.settings = gvars.constantsSettings;
			
			if( !$scope.settings.mapRows ){
				$scope.settings.mapRows = [];
			}
									
			if( Object.keys( $scope.settings ).length == 0 ){
				return true;
			}
			
			$scope.settings = $scope.prepareData( $scope.settings );
			
			$scope.modalScope.loading( "Please, wait." );
			return Promise.all( [	
				$scope.getCategoryAttr( $scope.settings.fWarehouseCategoryId ), 
				$scope.getCategoryAttr( $scope.settings.fWarehouseBufferCategoryId )
				] )
			.spread( function( cat, catBuffer){
				$scope.category = cat;
				$scope.categoryBuffer = catBuffer;
								
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	}
	
	$timeout(function() {
		$scope = $.extend( $scope, scopeBody);
		$scope.init();
	});
} )