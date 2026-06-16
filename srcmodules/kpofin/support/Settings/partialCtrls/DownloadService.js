app.controller( 'DownloadServiceCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['DownloadServiceCtrl'] = $scope;
	app.controllers['DownloadServiceCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		settings:{
			rows: []
		},
		wPopUpWindow : null,
		
		selectOtObject : function( pref, subtype, key, description, obj, objPrefix ) {
			return app.controllers.mainCtrl.selectOtObject( pref+key, subtype, key, description, $scope, obj, objPrefix );
		},
		
		selectUser : function( row, inArray, varName ) {
			return app.controllers.mainCtrl.selectUser( row, inArray, varName, $scope )
		},
		
		addRule : function() {
			$scope.settings.rows.push( { areas : [] } );
			$timeout( () => { $scope.$apply(); } );
		},
		addRoot : function( row ) {
			row.areas.push( { rootID:null, rootName:null} );
			$timeout( () => { $scope.$apply(); } );
		},
		deleteRule: function( key1 ) {
			var row = _.find( $scope.settings.rows, { "$$hashKey": key1 } );
			if( row ) {
				_.remove( $scope.settings.rows, { "$$hashKey":key1 } );
			}
			$timeout( () => { $scope.$apply(); } );
		},
		deleteAreasItem: function( key1, key2 ) {
			var row = _.find( $scope.settings.rows, { "$$hashKey": key1 } );
			if( row ) {
				var ar = _.find( row.areas, { "$$hashKey": key2 } );
				if( ar ) {
					_.remove( row.areas, { "$$hashKey":key2 } );
				}
			}
			$timeout( () => { $scope.$apply(); } );
		},
		generateGUID : function( row) {
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data : {
					"func"	:	"kpofin.generateGUID"
				}
				
			}) )
			.then( function( res ) {
				$scope.modalScope.close();
				row.ruleGUID = res.guid;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => { $scope.$apply(); } );
			} )
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		saveSettings : function() {
			
			var k, i, newObj = $.extend( true, {}, $scope.settings );
			for( i = 0; i < newObj.rows.length; i++ ){
				if( newObj.rows[ i ][ '$$hashKey' ] ) {
					delete newObj.rows[ i ][ '$$hashKey' ];
					if( newObj.rows[ i ].areas.length > 0 ) {
						k = 0;
						for( k = 0; k < newObj.rows[ i ].areas.length; k++ ) {
							delete newObj.rows[ i ].areas[ k ][ '$$hashKey' ];
							delete newObj.rows[ i ].areas[ k ][ 'root_Path' ];
							delete newObj.rows[ i ].areas[ k ][ 'root_ID' ];
							newObj.rows[ i ].areas[ k ][ 'rootID' ] = newObj.rows[ i ].areas[ k ][ 'rootID' ].toString();
						}
					}
				}
			};
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data : {
					"func"	:	"kpofin.SaveDownloadServiceSettings",
					"data"	:	JSON.stringify( newObj )
				}
				
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
					return res
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		},
		
		initData : function() {
			
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data : {
					"func"	:	"kpofin.getDownloadServiceSettings"
				}
			} ) )
			.then( function( res ) {
				
				if( !!res.rows ) {
					$scope.settings = res;
				}
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				
				$scope.modalScope.alert( "Error", err.message, "error");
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
			//$scope.init();
		}
	}, 10 );
} )