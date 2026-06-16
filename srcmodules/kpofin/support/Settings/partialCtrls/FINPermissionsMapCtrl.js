app.controller( 'FINPermissionsMapCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['FINPermissionsMapCtrl'] = $scope;
	app.controllers['FINPermissionsMapCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		commonSettings: gvars.settings,
		logicalParents: gvars.logicalParents,
		invoiceCatattrsData:[],
		allInvoiceStatuses: gvars.allInvoiceStatuses,
		UGRecordModel : {'fieldValue':'UGID', 'fieldName':'UGName'},
		existSourcesTypes: [
			{	id:1,
				name:'User or group'
			}, {id:2,
				name:'From attribute'
			}
		],
		settings:{
			map:[]
		},
		
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		
		getEmptyRow: function(){
			return {
				status:null,
				sourceType:null,
				source:null,
				sourceName: "",
				see:true,
				seeContent:true,
				edit:false,
				add:false,
				fullAccess:false
			}
		},
		
		addNewRule: function() {
			$scope.settings.map.push( $scope.getEmptyRow() );
			$timeout( function() {
				$scope.$apply();
			} );
		},
		delMapRow: function( key) {
			var row = _.remove( $scope.settings.map, { "$$hashKey":key } );
			setTimeout( function(){ 
				$scope.$apply();
			} )
		},
		getUsersAndGroups: function( query ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url	: gvars.url,
				data: {
					"func"	:	"kpofin.getUsersAndGroups",
					"query" : 	query
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res.data;
				} else {
					return null;
				}
			} );
		},
		searchCallback : function ( key, query ) {
			var row = _.find( $scope.settings.map, { "$$hashKey":key } );
			if( row ) {
				
				return $scope.getUsersAndGroups( query )
				.then( function( data ){
					return data;
				} )
				.finally( function() {
					setTimeout(function(){ $scope.$apply(); });
				} )
			} else {
				throw new Error("Permission row is undefined.");
			}
		},
		changeFullAccess : function ( key ) {
			var row = _.find( $scope.settings.map, { "$$hashKey":key } );
			if( row && row.fullAccess ) {
				row.see = false;
				row.seeContent = false;
				row.edit = false;
				row.add = false;
				row.disableParticalAccess = true;
			} else {
				row.disableParticalAccess = false;
			}
		},
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		getAttrs: function(){
			if( $scope.commonSettings.FinanceInvoicesCategoryID ) {
				return $scope.getCategoryAttr( $scope.commonSettings.FinanceInvoicesCategoryID )
			} else {
				return Promise.resolve([]);
			}
		},
		saveSettings : function(){
			if( $scope.settings ) {
				var item,i;
				
				var newObj = $.extend( true, {}, $scope.settings );
				for( i = 0; i < newObj.map.length; i++ ){
					if( newObj.map[i].status || newObj.map[i].sourceType || newObj.map[i].source
						|| newObj.map[i].sourceName
					) {
						newObj.map[i].status = ( newObj.map[i].status ) ? parseInt( newObj.map[i].status ) : 0;
						newObj.map[i].sourceType = ( newObj.map[i].sourceType ) ? parseInt( newObj.map[i].sourceType ) : 0;
						newObj.map[i].source = ( newObj.map[i].source ) ? parseInt( newObj.map[i].source ) : 0;
						
						if( newObj.map[ i ][ '$$hashKey' ] ) {
							delete newObj.map[ i ][ '$$hashKey' ];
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
						"func"	:	"kpofin.savePermMapSettings",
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
		initData : function() {
			$scope.settings = gvars.permMapSettings;
			if( !$scope.settings.map ){
				$scope.settings.map = [];
			} else {
				var el, i = 0;
				for( i = 0; i < $scope.settings.map.length; i++ ) {
					el = $scope.settings.map[ i ];
					if( el.fullAccess ){
						el['disableParticalAccess'] = true;
					} else {
						el['disableParticalAccess'] = false;
					}
				}
			}
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getAttrs()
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
		}
	};
	$timeout(function() {
		$scope = $.extend( $scope, scopeBody);
		$scope.init();
	}, 200);
} )