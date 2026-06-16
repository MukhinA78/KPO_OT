app.controller( 'CommonSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['CommonSettingsCtrl'] = $scope;
	app.controllers['CommonSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsClassifications: gvars.existsClassifications,
		existsCategories: gvars.existsCategories,
		settings:{
			classifications:[]
		},
		
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectUser : function( key, inArray, varName, dataObj ) {
			return app.controllers.mainCtrl.selectUser( key, inArray, varName, dataObj )
		},
		
		selectOtObject : function( pref, subtype, key, description, rootID ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope, rootID );
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		getDictionaryFields : function( dictID ) {
			return app.controllers.mainCtrl.getDictionaryFields( dictID );
		},
		
		addClassification : function() {
			$scope.settings.classifications.push({
				ID : null
			});
		},
		
		delClassification : function( index ) {
			$scope.settings.classifications.splice( index, 1 );
			$timeout( () => { 
				$scope.$apply();
			} );
		},
		
		prepareData: function( obj ) {
			obj.SQAdministratorID = ( obj.SQAdministratorID ) ? parseInt( obj.SQAdministratorID ) : 0;
			obj.SQAnswerClass = ( obj.SQAnswerClass ) ? parseInt( obj.SQAnswerClass ) : 0;
			
			obj.SQCatNumberID = ( obj.SQCatNumberID ) ? parseInt( obj.SQCatNumberID ) : 0;
			obj.SQCategory = ( obj.SQCategory ) ? parseInt( obj.SQCategory ) : 0;
			
			obj.SQClass = ( obj.SQClass ) ? parseInt( obj.SQClass ) : 0;
			obj.SQCloseOutClass = ( obj.SQCloseOutClass ) ? parseInt( obj.SQCloseOutClass ) : 0;
			
			obj.SQCompClass = ( obj.SQCompClass ) ? parseInt( obj.SQCompClass ) : 0;
			obj.SQHistCategory = ( obj.SQHistCategory ) ? parseInt( obj.SQHistCategory ) : 0;
			
			obj.mainfolderID = ( obj.mainfolderID ) ? parseInt( obj.mainfolderID ) : 0;
			obj.sqTemplateID = ( obj.sqTemplateID ) ? parseInt( obj.sqTemplateID ) : 0;
			
			return obj;
		}, 
		
		saveSettings : function() {
			
			var newObj = $.extend( true, {}, $scope.settings );
			newObj = $scope.prepareData( newObj );
			
			$scope.modalScope.loading( "Waiting..." );
			
			Promise.resolve( $.ajax({
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"	:	"kpoedpm.SaveCommonSettings",
					"data"	:	JSON.stringify( newObj )
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert("", "Data successfuly saved", "message");
				} else {
					throw new Error( res.errMsg );
				}
			})
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally( function(){
				
			});
		},
		
		getSettings : function(){
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"	:	"kpoedpm.getCommonSettings"
				}
			} ) )
			.then( function( res ) {
				
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg );
				}
			} )
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		initData : function() {
			
			$scope.modalScope.loading( "Please, wait." );
			return Promise.all( [ $scope.getSettings() ] )
			.spread( function( settings ) {
				
				$scope.modalScope.close();
				$scope.settings = settings;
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