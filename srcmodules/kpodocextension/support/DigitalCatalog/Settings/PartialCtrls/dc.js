app.controller( 'DCSettingsCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['DCSettingsCtrl'] = $scope;
	app.controllers['DCSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		noPermissions : true,
		existsCategories : gv.existsCategories,
		existsDictionaries : gv.existsDictionaries,
		existsClassifications: gv.existsClassifications,
		allInvoiceStatuses: gv.allInvoiceStatuses,
		checkPermissionsStr: "Check permissions. Please wait.",
		isActive: ( !gv.isAdmin ) ? true : false,
		rules:[],
		filters:{},
		templateAttrs:[],
		getFilteredContent:function( event ) {
			if( event.keyCode == 13 ) {
				$scope.BindDocumentsData( $scope.filters );
			}
		},
		configureRule: function( key, documentID ) {
			let r, documentName;
			for( r of $scope.rules ) {
				if( r.documentID == documentID ) {
					documentName = r.document;
					break;
				}
			}
			$scope.editRuleDialog.show( documentID, {"templateAttrs" : $scope.templateAttrs, "documentName" : documentName } )
			.then( function( res ) {
				if( res.ok ) {
					return $scope.changeProjectType( $scope.projectType )
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( function() { $scope.$apply(); } );
			} )
		},
		checkPermissions : function() {
			return app.controllers.mainCtrl.checkPermissions()
			.then( function( res ){
				if( res.ok ) {
					$scope.noPermissions = !res.data;
					$scope.checkPermissionsStr = "Sorry you don't have permissions for it. Please contact to system administrator.";
					return Promise.resolve( true );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		getProjectsTypes : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getProjectsTypes"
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
		getDCSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDCSettings"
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
		getDocumentsByPrType: function( prTypeID, filters ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func" : "ddcatalog.getDocumentsByPrType",
					"prTypeID" : prTypeID,
					"filters" : JSON.stringify( filters )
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
		BindDocumentsData : function( filters = {} ) {
			if ( !( $scope.projectType && $scope.projectType.DataID ) ) {
				return
			}
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getDocumentsByPrType( $scope.projectType.DataID, filters )
			.then( function( documents ) {
				
				$scope.rules = [];
				if( documents.length > 0 ) {
					
					_.forEach( documents, function( document ) {
						
						if ( ( typeof document.Settings === 'string' || document.Settings instanceof String ) && document.Settings != '' ) {
							
							try{
								document.Settings = JSON.parse( document.Settings );
							} catch( e ){
								
								console.log( document.Settings );
							}
							if ( ( typeof document.Settings === 'string' || document.Settings instanceof String ) && document.Settings != '' ) {
								
								try{
									document.Settings = JSON.parse( document.Settings );
								} catch( e ) {
									
									console.log( document.Settings );
								}
							}
						}
						
						$scope.rules.push( {
							document: document.Name,
							documentType: document.Attr_DocumentType,
							discipline: document.Attr_Discipline,
							projectType: document.Attr_ProjectType,
							documentID: document.DataID,
							disabled: document.Disabled,
							isSettings: ( document.Settings && document.Settings.rules && document.Settings.rules.length > 0 ) ? 1 : 0,
							isWTM: document.isWTM
						} );
					} )
				}
				$scope.modalScope.close();
				return null;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		changeProjectType : function( prType ) {
			$scope.projectType = prType;
			$scope.BindDocumentsData();
		},
		initData : function() {
			
			return $scope.checkPermissions()
			.then( function( isPerm ){
				if( isPerm ){
					return Promise.all( [ $scope.getProjectsTypes(), $scope.getDCSettings() ] )
					.spread( function( types, settings ) {
						//console.log( rawSettings )
						$scope.projectTypes = types;
						$scope.templateAttrs = settings.templateAttrs;
						return Promise.resolve( true );
					} )
				} else {
					return Promise.resolve( false );
				}
			} )
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( res ){
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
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