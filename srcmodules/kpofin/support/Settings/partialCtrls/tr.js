app.controller( 'TravelRequestCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['TravelRequestCtrl'] = $scope;
	app.controllers['TravelRequestCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		attributes:[],
		existsCategories : gvars.existsCategories,
		UGRecordModel : {'fieldValue':'UGID', 'fieldName':'UGName'},
		settings : {
			relocateRules:[]
		},
		wPopUpWindow : null,
		
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectUser : function( key, inArray, varName, object, objectPref ) {
			return app.controllers.mainCtrl.selectUser( key, inArray, varName, $scope, object, objectPref )
		},
		addNewRelocationRule:() => {
			$scope.settings.relocateRules.push({
				"UserName":"",
				"UserID":null,
				"sourceName":"",
				"sourceID":null,
				"distanationName":"",
				"distanationID":null
			});
		},
		selectOtObject : function(pref, subtype, key, description, obj, objPref) {
			return app.controllers.mainCtrl.selectOtObject(pref, subtype, key, description, $scope, obj, objPref);
		},
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		changecategoryID : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.categoryID )
			.then( function( res ){
				$scope.attributes = res;
				console.log( res )
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		prepareData: function( obj ) {
			obj.DocumentTypeAttrID = parseInt( obj.DocumentTypeAttrID );
			obj.FI17AccountantMakerID = parseInt( obj.FI17AccountantMakerID );
			obj.FI68AccountantMakerID = parseInt( obj.FI68AccountantMakerID );
			obj.FI_17_AttributeID = parseInt( obj.FI_17_AttributeID );
			obj.TRDefaultAccountantID = parseInt( obj.TRDefaultAccountantID );
			obj.TRDefaultSenAccountantID = parseInt( obj.TRDefaultSenAccountantID );
			obj.TRDefaultSectionHeadID = parseInt( obj.TRDefaultSectionHeadID );
			obj.categoryID = parseInt( obj.categoryID );
			obj.rootfolder_ID = parseInt( obj.rootfolderID );
			if (obj.relocateRules) {
				for(o of obj.relocateRules){
					delete o["$$hashKey"]; 
				}
			}
			return obj
		},
		saveSettings : function() {
			
			if( $scope.settings ) {
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.TRSettingsUpdate",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ) {
					
					if( res.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message" );
						return null;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					setTimeout( function() { $scope.$apply(); } );
				} )
			}
		},
		deleteRow:(key)=>{
			_.remove($scope.settings.relocateRules, { "$$hashKey":key });
			setTimeout(function() { 
				$scope.$apply();
			});
		},
		initData : ()=>{
			
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data : {
					"func"	:	"kpofin.getTRSettings"
				}
			} ) )
			.then( function( res ) {
				if( res ) {
					
					$scope.settings = res;
					if (!$scope.settings.relocateRules) {
						
						$scope.settings.relocateRules = [];
					}
					if( $scope.settings.categoryID ) {
						return $scope.getCategoryAttr( $scope.settings.categoryID )
						.then( function( attrs ) {
							$scope.modalScope.close();
							$scope.attributes = attrs;
							return true;
						} )
					} else {
						$scope.modalScope.close();
					}
				} else {
					$scope.modalScope.close();
				}
			} )
			.caught( function( err ) {
				
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => { $scope.$apply(); } );
			} )
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$timeout( () => { $scope.$apply(); } );
		}
	}, 10 );
} )