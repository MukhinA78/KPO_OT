app.controller( 'ExportToXLSXCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['ExportToXLSXCtrl'] = $scope;
	app.controllers['ExportToXLSXCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		existsCategories : gv.existsCategories,
		isActive: ( !gv.isAdmin ) ? true : false,
		settings:{"attributesMap":[]},
		attributesMap:[],
		existCategories:[],
		attrTypes : [
			{	id : 1,
				name : "Standart"
			}, {
				id : 2,
				name : "Extension"
		} ],
		documentTypes : [
			{	id : 1,
				name : "List of Documents"
		} ],
		prepareData: function( obj ) {
			for( i = 0; i < obj.attributesMap.length; i++ ) {
				delete obj.attributesMap[i].attributes
				if( obj.attributesMap[ i ][ '$$hashKey' ] ) {
					delete obj.attributesMap[ i ][ '$$hashKey' ];
				}
			}
			return obj
		},
		addRowToMap : function() {
			$scope.attributesMap.push({
				documentType : null,
				categoryID : null,
				AttributeType : null,
				AttributeID : null,
				attributes: []
			} );
		},
		delMapRow : function( key ){
			_.remove( $scope.attributesMap, { "$$hashKey":key } );
			$timeout( () => $scope.$apply() );
		},
		changeAttrType : function( key ) {
			
			var row =_.find( $scope.attributesMap, item => item.$$hashKey == key );
			if( row ) {
				if( row.AttributeType == 1 ) { // Standart
					if( row.categoryID ) {
						$scope.modalScope.loading( "Please, wait." );
						return $scope.getCategoryAttr( row.categoryID )
						.then( function( res ){
							row.attributes = res;
							$scope.modalScope.close();
						} )
						.caught( function( err ) {
							$scope.modalScope.alert( "Error", err.message, "error");
						} )
						.finally( function() {
							$timeout( () => $scope.$apply() );
						} )
					}
				} else { // Extension
					if( row.categoryID ) {
						$scope.modalScope.loading( "Please, wait." );
						return $scope.getExtCategoryAttr( row.categoryID )
						.then( function( res ){
							row.attributes = res;
							$scope.modalScope.close();
						} )
						.caught( function( err ) {
							$scope.modalScope.alert( "Error", err.message, "error");
						} )
						.finally( function() {
							$timeout( () => $scope.$apply() );
						} )
					}
				}
			}
		},
		changeCategory : function( key ) {
			$scope.changeAttrType( key);
		},
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		getExtCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getExtCategoryAttr( catID );
		},
		saveSettings : function() {
			
			$scope.settings.attributesMap = $scope.attributesMap;
			
			var item, item1, newObj = $.extend( true, {}, $scope.settings );
			
			newObj = $scope.prepareData( newObj );
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.saveXLSXSettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Settings successpylly saved.", "message");
					return null;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( res ) {
					$scope.attributesMap = res;
					return Promise.map( $scope.attributesMap, function( item ) {
						
						if( item.AttributeType == 1 ) {
							return $scope.getCategoryAttr( item.categoryID )
							.then( function( res ) {
								item.attributes = res;
								return Promise.resolve( true );
							} )
						} else {
							return $scope.getExtCategoryAttr( item.categoryID )
							.then( function( res ) {
								item.attributes = res;
								return Promise.resolve( true );
							} )
						}
					} )
					.then( function() {
						return Promise.resolve( true );
					} )
				} )
				.then( function() {
					$scope.modalScope.close()
				} )
				.caught( function( err ) {
					$scope.isInit = false;
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		initData : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getXLSXSettings"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					if( !res.data ){
						res.data = {attributesMap:[]};
					}
					return Promise.resolve( res.data.attributesMap );
				} else {
					throw new Error( res.errMsg );
				}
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