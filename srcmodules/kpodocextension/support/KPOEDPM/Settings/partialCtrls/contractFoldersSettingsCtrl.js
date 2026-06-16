app.controller( 'contractFoldersSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['contractFoldersSettingsCtrl'] = $scope;
	app.controllers['contractFoldersSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		contractors: gvars.contractors,
		isInit: false,
		settings:{
			mapRows: []
		},
		
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		selectOtObject : function( pref, subtype, key, description, dataKey, valueKey ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope, null, dataKey, valueKey );
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		getDictionaryFields : function( dictID ) {
			return app.controllers.mainCtrl.getDictionaryFields( dictID );
		},
		
		deleteRow : function( key ) {
			_.remove( $scope.settings.mapRows, { "$$hashKey" : key } )
			$timeout( function() {
				$scope.$apply();
			} );
		},
		
		add : function() {
			
			$scope.settings.mapRows.push( {
				contractorID: null,
				ongoingFolderID: null,
				ongoingFolderName: null,
				outgoingFolderID: null,
				outgoingFolderName: null
			} );
			
			$timeout( () => { $scope.$apply(); } );
		},
		
		prepareData: function( obj ) {
			var item, newObj = $.extend( true, {}, obj );
			
			for ( item of newObj.mapRows ) {
				delete item['$$hashKey' ];
			}
			return newObj;
		},
		
		saveSettings : function() {
			
			let data = $scope.prepareData( $scope.settings );
			
			$scope.modalScope.loading( "Waiting..." );
			
			Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"	:	"kpoedpm.SaveContractFoldersSettings",
					"data"	:	JSON.stringify( data )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "", "Data successfuly saved", "message" );
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", messagesObj.error + ':' + err.message, "error" );
			} )
			.finally( function(){
				
			} );
		},
		
		getSettings : function(){
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"	:	"kpoedpm.getContractFoldersSettings"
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
				if( settings ) {
					$scope.settings = settings;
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