app.controller( 'sqClassificationsSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['sqClassificationsSettingsCtrl'] = $scope;
	app.controllers['sqClassificationsSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		isInit: false,
		existsClassifications: gvars.existsClassifications,
		settings:{
			classifications:[]
		},
		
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
	
		saveSettings : function() {
			
			$scope.modalScope.loading( "Waiting..." );
			let _class = [];
			for( c of $scope.settings.classifications ){
				_class.push( c.ID );
			}
			
			Promise.resolve( $.ajax({
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"				:	"kpoedpm.SaveSQSettings",
					"classifications"	:	JSON.stringify( _class )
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
				$scope.modalScope.alert("Error", messagesObj.error + ':' + err.message, "error");
			})
			.finally( function(){
				
			});
		},
		
		getSettings : function(){
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"	:	"kpoedpm.getSQClassifications"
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
				for( c of settings.classifications ) {
					$scope.settings.classifications.push( {
						"ID" : c
					} );
				}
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