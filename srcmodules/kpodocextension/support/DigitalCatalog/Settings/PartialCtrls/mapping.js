app.controller( 'MDRCreationStepsDataMappingCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['MDRCreationStepsDataMappingCtrl'] = $scope;
	app.controllers['MDRCreationStepsDataMappingCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		existsCategories : gv.existsCategories,
		existsDictionaries : gv.existsDictionaries,
		existsClassifications: gv.existsClassifications,
		allInvoiceStatuses: gv.allInvoiceStatuses,
		isActive: ( !gv.isAdmin ) ? true : false,
		settings:{"categoriesMap":[]},
		categoriesMap:[],
		//existCategories:[],
		existWFSteps:[],
		stepsOrder:[],
		prepareData: function( obj ) {
			for( i = 0; i < obj.categoriesMap.length; i++ ){
				if( obj.categoriesMap[ i ][ '$$hashKey' ] ) {
					delete obj.categoriesMap[ i ][ '$$hashKey' ];
				}
			}
			return obj
		},
		addStep: function() {
			if( !$scope.stepsOrder ) {
				$scope.stepsOrder = [];
			}
			
			$scope.stepsOrder.push( {
				type:0,
				stepID:-1
			} );
			$timeout( () => $scope.$apply() );
		},
		addGroupStep: function() {
			$scope.stepsOrder.push({
				type:1,
				gr:[]
			});
			$timeout( () => $scope.$apply() );
		},
		addGStep: function( key ) {
			var row =_.find( $scope.stepsOrder, item => item.$$hashKey == key );
			if( row ) {
				row.gr.push( {
					type:0,
					stepID:-1
				} );
				$timeout( () => $scope.$apply() );
			}
		},
		delStepRow : function( key ) {
			_.remove( $scope.stepsOrder, { "$$hashKey":key } );
			$timeout( () => $scope.$apply() );
		},
		delStepRowinGr: function( key, key1 ){
			var row =_.find( $scope.stepsOrder, item => item.$$hashKey == key );
			if( row ){
				_.remove( row.gr, { "$$hashKey":key1 } );
			}
			$timeout( () => $scope.$apply() );
		},
		addRowToMap: function() {
			$scope.categoriesMap.push( {} );
			$timeout( () => $scope.$apply() );
		},
		delMapRow: function( key ){
			_.remove( $scope.categoriesMap, { "$$hashKey":key } );
			$timeout( () => $scope.$apply() );
		},
		saveSettings : function() {
			
			$scope.settings.categoriesMap = $scope.categoriesMap;
			$scope.settings.stepsOrder = $scope.stepsOrder;
			
			var item, item1, newObj = $.extend( true, {}, $scope.settings );
			
			newObj = $scope.prepareData( newObj );
			for ( item of newObj.categoriesMap ) {
				delete item['$$hashKey' ];
			}
			for ( item of newObj.stepsOrder ) {
				delete item.$$hashKey
				if( item.type == 1 ) {
					for ( item1 of item.gr ) {
						delete item1[ '$$hashKey' ]
					}
				}
			}
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.saveMappingSettings",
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
				.then( function( res ){
					$scope.modalScope.close();
					$scope.categoriesMap = res.categoriesMap;
					$scope.stepsOrder = res.stepsOrder;
					//$scope.existCategories = res.categories;
					$scope.existWFSteps = res.wfSteps;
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
					"func"	:	"ddcatalog.getMappingSettings"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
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