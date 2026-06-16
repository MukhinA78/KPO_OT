app.controller( 'AttrExtCtrl', function( $scope, $timeout, $controller, Model ) {
	gv.controllerInstances['AttrExtCtrl'] = $scope;
	app.controllers['AttrExtCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		img_pref : gv.imgPrefix,
		extSettings : [],
		attrTypes: [ {"ID" : 1, "Name" : "Compaund Text" } ],
		model : new Model(),
		existsCategories : gv.existsCategories,
		addAttribute : function(){
			$scope.extSettings.push( {
				"CategoryID" : null,
				"AttributeID" : null,
				"AttributeType": null,
				"Definition" : null,
				"Values":[]
			} );
		},
		deleteSvedDefinition : function( attrID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.deleteDefinition",
					"attrID":	attrID
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		deleteDefinition : function( key ) {
			var row =_.find( $scope.extSettings, item => item.$$hashKey == key );
			if( row ) {
				if( row.AttributeID ) {
					$scope.modalScope.loading( "Please, wait." );
					return $scope.deleteSvedDefinition( row.AttributeID )
					.then( function( res ){
						_.remove( $scope.extSettings, { "$$hashKey":key } );
						$scope.modalScope.close();
						$timeout( () => $scope.$apply() );
						return true;
					} )
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", err.message, "error");
					} )
				} else {
					_.remove( $scope.extSettings, { "$$hashKey":key } );
					return true;
				}
			}
		},
		changeDefinition : function( key ) {
			var row =_.find( $scope.extSettings, item => item.$$hashKey == key );
			if( row ) {
				if( !( row.CategoryID ) || !( row.AttributeID ) || !( row.AttributeType ) ){
					$scope.modalScope.alert( "", "To continue, fill in the fields and save.", "warning");
					return
				}
				
				$scope.editDefinitionDialog.show( row.CategoryID, row.AttributeID, row.AttributeType, row.Definition )
				.then( function( res ) {
					if( res.ok && res.data ) {
						// do save
						row.Definition = res.data;
						return $scope.saveItem( row.CategoryID, row.AttributeID, row.AttributeType, JSON.stringify( res.data ), (res.data.AttributeName)?res.data.AttributeName:'' )
					}
				} )
			}
		},
		prepareData: function( obj ) {
			var i;
			for( i = 0; i < obj.length; i++ ) {
				if( obj[ i ][ '$$hashKey' ] ) {
					delete obj[ i ][ '$$hashKey' ];
				}
			}
			return obj
		},
		saveItem : function( CatID, AttrID, AttrType, Def, AttrName ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"			:	"ddcatalog.saveItemExtSettings",
					"CatID"			:	CatID,
					"AttrID"		:	AttrID,
					"AttributeName"	:	AttrName,
					"AttrType"		:	AttrType,
					"Definition"	:	Def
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
		save : function(){
			if( $scope.extSettings ) {
				
				var newObj = $.extend( true, [], $scope.extSettings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.saveExtSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "Settings successpylly saved.", "message")
						.then( function() {
							$scope.isInit = false;
							$scope.init();
						} )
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
			}
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( res ) {
					
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					
					$scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		getExtSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getExtSettings"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		initData : function() {
			
			return $scope.getExtSettings()
			.then( function( settings ) {
				
				$scope.extSettings = settings;
				return Promise.map( $scope.extSettings, function( srow ) {
					if( !srow.Definition ) {
						return Promise.resolve( true );
					}
					srow.Definition = JSON.parse(srow.Definition);
					if (typeof srow.Definition === 'string' || srow.Definition instanceof String) {
						srow.Definition = JSON.parse(srow.Definition);
					}
					
					srow.values = JSON.parse( ( srow.values )?srow.values:"[]");
					
					return Promise.map( srow.Definition.items, function( row ) {
						if( row.dictID ) {
							return $scope.settingsModel.getDictionaryFields( row.dictID )
							.then( function( resAttrs ){
								row.dictFields = resAttrs;
							} )
						} else {
							return Promise.resolve( true );
						}
					} )
					.then( function() {
						$scope.modalScope.close();
						srow.Definition = JSON.stringify( srow.Definition );
						return Promise.resolve( true );
					} )
				} )
				.then( function(){
					$scope.modalScope.close();
					return Promise.resolve( true );
				} )
			} )
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init()
			
		}
	}, 10 );
} )