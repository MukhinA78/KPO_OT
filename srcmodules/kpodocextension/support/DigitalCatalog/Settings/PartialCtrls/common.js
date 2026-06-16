app.controller( 'CommonSettingsCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['CommonSettingsCtrl'] = $scope;
	app.controllers['CommonSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		existsCategories : gv.existsCategories,
		existsDictionaries : gv.existsDictionaries,
		existsClassifications: gv.existsClassifications,
		allInvoiceStatuses: gv.allInvoiceStatuses,
		isActive: ( gv.isAdmin ) ? true : false,
		settings:{},
		prepareData: function( obj ) {
			obj.MDRCreationWFMapID = ( obj.MDRCreationWFMapID ) ? parseInt( obj.MDRCreationWFMapID ) : 0;
			obj.MDRCompaundTemplateID = ( obj.MDRCompaundTemplateID ) ? parseInt( obj.MDRCompaundTemplateID ) : 0;
			obj.MDRCompaundTemplateExtID = ( obj.MDRCompaundTemplateExtID ) ? parseInt( obj.MDRCompaundTemplateExtID ) : 0;
			obj.MDRCompaundTemplateName = ( obj.MDRCompaundTemplateName ) ? obj.MDRCompaundTemplateName :'';
			obj.MDRCompaundTemplateExtName = ( obj.MDRCompaundTemplateExtName ) ? obj.MDRCompaundTemplateExtName :'';
			obj.MDRCompaundClassificationID = ( obj.MDRCompaundClassificationID ) ? parseInt( obj.MDRCompaundClassificationID ) : 0;
			
			obj.adminsGroupID = ( obj.adminsGroupID ) ? parseInt( obj.adminsGroupID ) : 0;
			obj.adminsGroupName = ( obj.adminsGroupName ) ? obj.adminsGroupName :'';
			
			obj.DCRootID = ( obj.DCRootID ) ? parseInt( obj.DCRootID ) : 0;
			obj.DCRootName = ( obj.DCRootName ) ? obj.DCRootName :'';
			
			obj.MDRGeniralID = ( obj.MDRGeniralID ) ? parseInt( obj.MDRGeniralID ) : 0;
			obj.MDRPTAttributeID = ( obj.MDRPTAttributeID ) ? parseInt( obj.MDRPTAttributeID ) : 0;
			
			obj.DCCategoryID = ( obj.DCCategoryID ) ? parseInt( obj.DCCategoryID ) : 0;
			obj.PTAttributeID = ( obj.PTAttributeID ) ? parseInt( obj.PTAttributeID ) : 0;
			obj.DisciplineAttributeID = ( obj.DisciplineAttributeID ) ? parseInt( obj.DisciplineAttributeID ) : 0;
			obj.DocTypeAttributeID = ( obj.DocTypeAttributeID ) ? parseInt( obj.DocTypeAttributeID ) : 0;
			obj.DisabledAttributeID = ( obj.DisabledAttributeID ) ? parseInt( obj.DisabledAttributeID ) : 0;
			obj.WellNumberAttributeID = ( obj.WellNumberAttributeID ) ? parseInt( obj.WellNumberAttributeID ) : 0;
			obj.AssignNotificationTemplateID = ( obj.AssignNotificationTemplateID ) ? obj.AssignNotificationTemplateID : '';
			obj.FinishWFNotificationTemplateId = ( obj.FinishWFNotificationTemplateId ) ? obj.FinishWFNotificationTemplateId : '';
			obj.SupportingMaterialsFolderName = ( obj.SupportingMaterialsFolderName ) ? obj.SupportingMaterialsFolderName : '';
			obj.DocumentListTemplateName = ( obj.DocumentListTemplateName ) ? obj.DocumentListTemplateName : '';
			obj.DocumentListTemplateID = ( obj.DocumentListTemplateID ) ? parseInt( obj.DocumentListTemplateID ) : 0;
			obj.DocListFileName = ( obj.DocListFileName ) ? obj.DocListFileName : '';
			obj.DocListZIPFileName = ( obj.DocListZIPFileName ) ? obj.DocListZIPFileName : '';
			obj.WTMURL = ( obj.WTMURL ) ? obj.WTMURL : '';
			
			obj.DocHarvesterURL = ( obj.DocHarvesterURL ) ? obj.DocHarvesterURL : '';
			obj.DocHarvesterUserID = ( obj.DocHarvesterUserID ) ? obj.DocHarvesterUserID : '';
			obj.DocHarvesterUserSecret = ( obj.DocHarvesterUserSecret ) ? obj.DocHarvesterUserSecret : '';
			return obj
		},
		getAuthHarvesterTicket: function( info = true) {
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
					data: {
					"func"	:	"ddcatalog.getAuthTokens",
					"clientID":$scope.settings.DocHarvesterUserID,
					"clientSecret":$scope.settings.DocHarvesterUserSecret
				}
			} ) )
			.then( function( res ){
				
				if( !res.ok ) {
					throw new Error( res.errMsg );
				}
				if( info ) {
					$scope.modalScope.alert( "Token info", res.data.data.token, "information" );
					return true
				}
				
				return Promise.resolve( res.data.data.authorization )
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		createTestXLSX: function() {
			$scope.modalScope.loading( "Please, wait." );
			return this.getAuthHarvesterTicket( false )
			.then( function ( Authorization ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
						data: {
						"func"	:	"ddcatalog.createTestXLSX",
						"authorization":Authorization,
					}
				} ) )
				.then( function( res ) {
					
					if( !res.ok ) {
						throw new Error( res.errMsg );
					}
					$scope.modalScope.alert( "Info", "Success! See Downloaded tab.", "information" );
					let type = 'application/octet-stream';
					const blob = new Blob( [ app.controllers.mainCtrl.base64ToArrayBuffer( res.data.data.fileBytes ) ], { type } );
					const a = document.createElement( 'a' );
					a.style = 'display: none';
					document.body.appendChild( a );
					let url = URL.createObjectURL( blob );
					a.href = url;
					a.download = res.data.data.fileName;
					a.click();
					return true;
				} )
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		changeMDRGeniralCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.MDRGeniralID )
			.then( function( res ){
				$scope.MDRGeniralAttrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		changeDCCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.DCCategoryID )
			.then( function( res ){
				$scope.DCCategoryAttrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		getCategoryAttr : function( catID ){
			return app.controllers.mainCtrl.getCategoryAttr( catID );
		},
		selectOtObject : function( pref, subtype, key, description, rootID ) {
			return app.controllers.mainCtrl.selectOtObject( pref, subtype, key, description, $scope );
		},
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		saveSettings : function(){
			if( $scope.settings ) {
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.saveCommonSettings",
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
			}
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( data ){
					
					$scope.settings = data;
					return Promise.all( [ $scope.getCategoryAttr( $scope.settings.DCCategoryID ), $scope.getCategoryAttr( $scope.settings.MDRGeniralID ) ] )
					.spread( function( cats, cats1 ) {
						$scope.DCCatAttrsData = cats;
						$scope.MDRGeniralAttrsData = cats1;
						$scope.modalScope.close();
						return null;
					} )
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" );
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
					"func"	:	"ddcatalog.getCommonSettings"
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