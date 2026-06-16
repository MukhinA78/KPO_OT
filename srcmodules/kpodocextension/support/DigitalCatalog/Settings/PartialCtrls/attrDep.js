app.controller( 'AttrDepCtrl', function( $scope, $timeout, $controller, Model ) {
	gv.controllerInstances['AttrDepCtrl'] = $scope;
	app.controllers['AttrDepCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		img_pref : gv.imgPrefix,
		depSettings : [],
		attrTypes: [ { "ID" : 1, "Name" : "Compaund Text" } ],
		model : new Model(),
		existsCategories : gv.existsCategories,
		secondaryPrefix: "Secondary_",
		primaryPrefix: "Primary_",
		addDependence : function(){
			$scope.depSettings.push( {
				"primaryAttr" : {
					"Attributes" : [],
					"CategoryID" : null,
					"AttributeID" : null,
					"IsExtensionAttr": false,
					"Value" : null
				},
				"secondaryAttr" : {
					"Attributes" : [],
					"CategoryID" : null,
					"AttributeID" : null,
					"IsExtensionAttr": false,
					"Clear":false,
					"Value" : null
				},
				"actions": {} /* { sAttrCat_sAttrID : <action> } disable, hide, setValue */
			} );
		},
		prepareData: function( obj ) {
			var i, j;
			for( i = 0; i < obj.length; i++ ) {
				if( obj[ i ][ '$$hashKey' ] ) {
					delete obj[ i ][ '$$hashKey' ];
				}
				if( obj[ i ][ 'primaryAttr' ] && obj[ i ][ 'primaryAttr' ][ 'definition' ] ) {
					delete obj[ i ][ 'primaryAttr' ][ 'definition' ];
				}
				if( obj[ i ][ 'primaryAttr' ] && obj[ i ][ 'primaryAttr' ][ 'Attribute' ] ) {
					delete obj[ i ][ 'primaryAttr' ][ 'Attribute' ];
				}
				if( obj[ i ][ 'primaryAttr' ] && obj[ i ][ 'primaryAttr' ][ 'Attributes' ] ) {
					delete obj[ i ][ 'primaryAttr' ][ 'Attributes' ];
				}
				if( obj[ i ][ 'primaryAttr' ] && obj[ i ][ 'primaryAttr' ][ 'AttributeKey' ] ) {
					delete obj[ i ][ 'primaryAttr' ][ 'AttributeKey' ];
				}
				
				if( obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ][ 'definition' ] ) {
					delete obj[ i ][ 'secondaryAttr' ][ 'definition' ];
				}
				if( obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ][ 'AttributeKey' ] ) {
					delete obj[ i ][ 'secondaryAttr' ][ 'AttributeKey' ];
				}
				if( obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ][ 'Attribute' ] ) {
					delete obj[ i ][ 'secondaryAttr' ][ 'Attribute' ];
				}
				if( obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ] && obj[ i ][ 'secondaryAttr' ][ 'Attributes' ] ) {
					delete obj[ i ][ 'secondaryAttr' ][ 'Attributes' ];
				}
			}
			return obj;
		},
		deleteRow : function( key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				_.remove( $scope.depSettings, { "$$hashKey":key } );
			}
		},
		
		getSecondaryInfo : function( row ) {
			try{
				let act, actDescr, action = row.actions[ row.secondaryAttr.CategoryID + '_'+ row.secondaryAttr.AttributeID ];
				for( act of $scope.actions ) {
					if( act.ID == action ) {
						actDescr = act.Name;
					}
				}
				let primaryStr = "", i = 0;
				for( pr of $scope.depSettings ) {
					if( pr.secondaryAttr.CategoryID == row.secondaryAttr.CategoryID && 
						pr.secondaryAttr.AttributeID == row.secondaryAttr.AttributeID ) {
							
						let condition = ( pr.primaryAttr.Condition == 1 ) ? "=" : ( pr.primaryAttr.Condition == 2 ) ? "!=" : "undefined";
						let val = ( pr.primaryAttr.Attribute.displayValue ) ? pr.primaryAttr.Attribute.displayValue : pr.primaryAttr.Value;
						let _or = (i>0)? "<b class=\"color__Brown\">or&nbsp;</b>" : "";
						primaryStr += "<li>" + _or +
						"<b class=\"color__Black\">Attribute&nbsp;</b><b class=\"color__Blue\">" + pr.primaryAttr.Attribute.definitionName + "/" + pr.primaryAttr.Attribute.DisplayName + "</b>&nbsp;" +
						"<b class=\"color__Green\">" + condition + "&nbsp;[" + val + "]</b>"
						"</li>"
						i+=1;
					}
				}
				
				let message = "<ul class='messageUl'>" +
					"<li>" + 
					"<b class=\"color__Black\">The Attribute&nbsp;</b><b class=\"color__Blue\">" + row.secondaryAttr.Attribute.definitionName + "/" + row.secondaryAttr.Attribute.DisplayName + "</b>&nbsp;<b class=\"color__Black\">&nbsp;will be&nbsp;</b>(" +
					"<b class=\"color__Green\">" + actDescr + "</b>)" + "</b>&nbsp;<b class=\"color__Brown\">&nbsp;if&nbsp;</b>" +
					"<ul>" +
					primaryStr + 
					"</ul>" +
					"</li>" +
				"</ul>"
	
				$scope.modalScopeHtml.alert( "", message, "info" );
			} catch {
				
			}
		},
		changePrimaryCategory : function( key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getCategoryAttr( row.primaryAttr.CategoryID )
				.then( function( res ){
					row.primaryAttr.Attributes = res;
					row.primaryAttr.AttributeID = null;
					row.primaryAttr.Attribute = {};
					row.primaryAttr.IsExtensionAttr = false;
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		changeSecondaryCategory : function( key ) {
			
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getCategoryAttr( row.secondaryAttr.CategoryID )
				.then( function( res ){
					
					row.secondaryAttr.Attributes = res;
					row.secondaryAttr.AttributeID = null;
					row.secondaryAttr.Attribute = {};
					row.secondaryAttr.IsExtensionAttr = false;
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		changeSecondaryAttribute : function( key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				
				let attrKeys = row.secondaryAttr.AttributeKey.split("_");
				row.secondaryAttr.AttributeID = parseInt( attrKeys[ 0 ] );
				row.secondaryAttr.IsExtensionAttr = parseInt( attrKeys[ 1 ] );
				
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getAttrDef( row.secondaryAttr.CategoryID, row.secondaryAttr.AttributeID, row.secondaryAttr.IsExtensionAttr )
				.then( function( res ) {
					
					if( row.secondaryAttr.IsExtensionAttr ) {
						row.secondaryAttr.Attribute = $.extend( true, {}, res );
					} else {
						row.secondaryAttr.Attribute = res;
					}
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( function() { $scope.$apply(); } );
				} )
			}
		},
		changeAction : function( key, sKey ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				row.secondaryAttr.Value = null;
				$timeout( function() { $scope.$apply(); } );
			}
		},
		changePrimaryAttribute : function( key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				
				let attrKeys = row.primaryAttr.AttributeKey.split("_");
				row.primaryAttr.AttributeID = parseInt( attrKeys[ 0 ] );
				row.primaryAttr.IsExtensionAttr = parseInt( attrKeys[ 1 ] );
				
				$scope.modalScope.loading( "Please, wait." );
				return $scope.getAttrDef( row.primaryAttr.CategoryID, row.primaryAttr.AttributeID, row.primaryAttr.IsExtensionAttr )
				.then( function( res ){
					console.log( res );
					if( row.primaryAttr.IsExtensionAttr ) {
						row.primaryAttr.Attribute = $.extend( true, {}, res );
					} else {
						row.primaryAttr.Attribute = res;
					}
					
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( function() { $scope.$apply(); } );
				} )
			}
		},
		getAttrDef : function( catID, attrID, isExt ) {
			
			if( isExt ) {
				return app.controllers.mainCtrl.getExtAttrDef( catID, attrID );
			} else {
				return app.controllers.mainCtrl.getAttrDef( catID, attrID );
			}
		},
		getCategoryAttr : function( catID ){
			return Promise.all( [ app.controllers.mainCtrl.getExtCategoryAttr( catID ), app.controllers.mainCtrl.getCategoryAttr( catID ) ] )
			.spread( function( extAttr, attr ) {
				if( !extAttr ) {
					return attr
				} else {
					return _.union( extAttr, attr );
				}
				
			} );
		},
		changePrimaryValueCallBack : function( val, key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				row.primaryAttr.Value = val;
				$timeout( function() { $scope.$apply(); } );
			}
		},
		changeSecondaryValueCallBack : function( val, key ) {
			var row =_.find( $scope.depSettings, item => item.$$hashKey == key );
			if( row ) {
				
				row.secondaryAttr.Value = val;
				$timeout( function() { $scope.$apply(); } );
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
					$timeout( function() { $scope.$apply(); } );
				} )
			}
		},
		getDepSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDepSettings"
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
		getAttrDisplayValue : function( catID, attrID, Value, isExt ) {
			if( !isExt ) {
				return $scope.getCatAttrDisplayValue( catID, attrID, Value );
				
			} else {
				return $scope.getCatAttrDisplayExtValue( catID, attrID, Value );
			}
		},
		getCatAttrDisplayExtValue : function( catID, attrID, Value ) {
			return Promise.resolve( null );
		},
		getCatAttrDisplayValue : function( catID, attrID, Value ) {
			
			if( Array.isArray( Value ) ) {
				Value = Value[0];
			}
			if( !Value ) {
				return Promise.resolve( null );
			}
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getAttrDisplayValue",
					"CatID" : catID,
					"AttrID" : attrID,
					"Value" : Value
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					return Promise.resolve( "" );
				}
			} )
		},
		initSecondaryData : function( sec_row ) {
			
			return $scope.getCategoryAttr( sec_row.CategoryID )
			.then( function( res ) {
				sec_row.Attributes = res;
				if( sec_row.AttributeID ) {
					return $scope.getAttrDef( sec_row.CategoryID, sec_row.AttributeID, !!sec_row.IsExtensionAttr )
					.then( function( res ) {
						
						sec_row.Attribute = res;
						let __val = sec_row.Value;
						if( !Array.isArray( __val ) ) {
							sec_row.Attribute.Values = ( sec_row.Value )?[ sec_row.Value ]:[];
							sec_row.Attribute.values = ( sec_row.Value )?[ sec_row.Value ]:[];
						} else {
							sec_row.Attribute.Values = ( sec_row.Value ) ? sec_row.Value : [];
							sec_row.Attribute.values = ( sec_row.Value ) ? sec_row.Value : [];
						}
						sec_row.AttributeKey = sec_row.AttributeID + "_" + ( ( sec_row.IsExtensionAttr ) ? 1 : 0 ).toString();
						
						/*
						return $scope.getAttrDisplayValue( sec_row.CategoryID, sec_row.AttributeID, sec_row.Value, sec_row.IsExtensionAttr )
						.then( function( res ) {
							sec_row.Attribute.displayValue = res;
							return Promise.resolve( true );
						} )
						*/return Promise.resolve( true );
					} )
				} else {
					return Promise.resolve( true );
				}
			} )
		},
		initData : function() {
			
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getDepSettings()
			.then( function( settings ) {
				$scope.depSettings = settings;
				
				return Promise.map( $scope.depSettings, function( srow ) {
					return $scope.getCategoryAttr( srow.primaryAttr.CategoryID )
					.then( function( res ){
						srow.primaryAttr.Attributes = res;
						return $scope.getAttrDef( srow.primaryAttr.CategoryID, srow.primaryAttr.AttributeID, !!srow.primaryAttr.IsExtensionAttr )
						.then( function( res ) {
							srow.primaryAttr.Attribute = res;
							let __val = srow.primaryAttr.Value;
							if( !Array.isArray( __val ) ) {
								srow.primaryAttr.Attribute.Values = ( srow.primaryAttr.Value) ? [ srow.primaryAttr.Value ] : [];
								srow.primaryAttr.Attribute.values = ( srow.primaryAttr.Value) ? [ srow.primaryAttr.Value ] : [];
							} else {
								srow.primaryAttr.Attribute.Values = ( srow.primaryAttr.Value) ? srow.primaryAttr.Value : [];
								srow.primaryAttr.Attribute.values = ( srow.primaryAttr.Value) ? srow.primaryAttr.Value : [];
							}
							srow.primaryAttr.AttributeKey = srow.primaryAttr.AttributeID + "_" + ( ( srow.primaryAttr.IsExtensionAttr ) ? 1 : 0 ).toString();
							if( !srow.primaryAttr.IsExtensionAttr && Array.isArray( srow.primaryAttr.Value ) ) {
								srow.primaryAttr.Value = srow.primaryAttr.Value[ 0 ];
							}
							/*
							return $scope.getAttrDisplayValue(
									srow.primaryAttr.CategoryID, 
									srow.primaryAttr.AttributeID,
									srow.primaryAttr.Value,
									srow.primaryAttr.IsExtensionAttr )
							.then( function( res ) {
								srow.primaryAttr.Attribute.displayValue = res;
								
								return $scope.initSecondaryData( srow.secondaryAttr )
								.then( function( res ) {
									return res
								} )
							} )
							.caught( function( err ) {
								throw new Error( "Get displayValue error:", err.message )
							} )
							*/
							return $scope.initSecondaryData( srow.secondaryAttr )
							.then( function( res ) {
								return res
							} )
							.caught( function( err ) {
								throw new Error( "Get displayValue error:", err.message )
							} )
						} )
					} )
				} )
				.then( function(){
					
					$scope.modalScope.close();
					return Promise.resolve( true );
				} )
				.caught( function( err ) {
					throw new Error(  err.message )
				} )
			} )
		}
	}
	$scope.save = function(){
		if( $scope.depSettings ) {
			
			var newObj = $.extend( true, [], $scope.depSettings );
			
			newObj = $scope.prepareData( newObj );
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.saveDepSettings",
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
	}
	$scope.prefix = $scope.$id;
	$scope.conditions = [ {
			ID:1,
			Name:"Equal"
		}, {
			ID:2,
			Name:"Not equal"
		} ];
	$scope.actions = [ {
			ID:1,
			Name:"Hidden"
		}, {
			ID:2,
			Name:"Disabled"
		}, {
			ID:3,
			Name:"Set Value"
	} ];
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init()
		}
	}, 10 );
} )