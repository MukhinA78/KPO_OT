app.controller( 'CommonSettings', function( $scope, $timeout ) {
	gvars.controllerInstances['CommonSettings'] = $scope;
	app.controllers['CommonSettings'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		existsCategories : gvars.existsCategories,
		existsClassifications: gvars.existsClassifications,
		scoreTypes: gvars.scoreTypes,
		existsWFMaps: gvars.existsWFMaps,
		prepareData: function( obj ) {
			obj.nInhClassifications = ( obj.nInhClassifications ) ? obj.nInhClassifications : [];
			obj.UreleaseDateAttributeID = ( obj.UreleaseDateAttributeID ) ? parseInt( obj.UreleaseDateAttributeID ) : 0;
			obj.UMreleaseDateAttributeID = ( obj.UMreleaseDateAttributeID ) ? parseInt( obj.UMreleaseDateAttributeID ) : 0;
			obj.WMMreleaseDateAttributeID = ( obj.WMMreleaseDateAttributeID ) ? parseInt( obj.WMMreleaseDateAttributeID ) : 0;
			obj.EXPDreleaseDateAttributeID = ( obj.EXPDreleaseDateAttributeID ) ? parseInt( obj.EXPDreleaseDateAttributeID ) : 0;
			obj.WFInitDateAttributeID = ( obj.WFInitDateAttributeID ) ? parseInt( obj.WFInitDateAttributeID ) : 0;
			obj.RecivedByMIVQDateAttributeID = ( obj.RecivedByMIVQDateAttributeID ) ? parseInt( obj.RecivedByMIVQDateAttributeID ) : 0;
			obj.LastActionByAttributeID = ( obj.LastActionByAttributeID ) ? parseInt( obj.LastActionByAttributeID ) : 0;
			obj.AttributesCategoryID = ( obj.AttributesCategoryID ) ? parseInt( obj.AttributesCategoryID ) : 0;
			obj.ObjectTypeAttributeID = ( obj.ObjectTypeAttributeID ) ? parseInt( obj.ObjectTypeAttributeID ) : 0;
			obj.AgreementTypeAttributeID = ( obj.AgreementTypeAttributeID ) ? parseInt( obj.AgreementTypeAttributeID ) : 0;
			obj.ContractorNameAttributeID = ( obj.ContractorNameAttributeID ) ? parseInt( obj.ContractorNameAttributeID ) : 0;
			obj.ContractorNumberAttributeID = ( obj.ContractorNumberAttributeID ) ? parseInt( obj.ContractorNumberAttributeID ) : 0;
			obj.ContractNumberAttributeID = ( obj.ContractNumberAttributeID ) ? parseInt( obj.ContractNumberAttributeID ) : 0;
			obj.ContractTypeAttributeID = ( obj.ContractTypeAttributeID ) ? parseInt( obj.ContractTypeAttributeID ) : 0;
			obj.VendorCodeAttributeID = ( obj.VendorCodeAttributeID ) ? parseInt( obj.VendorCodeAttributeID ) : 0;
			obj.VendorNameAttributeID = ( obj.VendorNameAttributeID ) ? parseInt( obj.VendorNameAttributeID ) : 0;
			obj.ContractNameAttributeID = ( obj.ContractNameAttributeID ) ? parseInt( obj.ContractNameAttributeID ) : 0;
			obj.ValidityStartAttributeID = ( obj.ValidityStartAttributeID ) ? parseInt( obj.ValidityStartAttributeID ) : 0;
			obj.ValidityEndAttributeID = ( obj.ValidityEndAttributeID ) ? parseInt( obj.ValidityEndAttributeID ) : 0;
			obj.ContractOwnerAttributeID = ( obj.ContractOwnerAttributeID ) ? parseInt( obj.ContractOwnerAttributeID ) : 0;
			obj.CloseFlagAttributeID = ( obj.CloseFlagAttributeID ) ? parseInt( obj.CloseFlagAttributeID ) : 0;
			obj.FeedBackCategoryID = ( obj.FeedBackCategoryID ) ? parseInt( obj.FeedBackCategoryID ) : 0;
			obj.ExpeditorAttributeID = ( obj.ExpeditorAttributeID ) ? parseInt( obj.ExpeditorAttributeID ) : 0;
			obj.WMMManagerAttributeID = ( obj.WMMManagerAttributeID ) ? parseInt( obj.WMMManagerAttributeID ) : 0;
			obj.PAFBMapID = ( obj.PAFBMapID ) ? parseInt( obj.PAFBMapID ) : 0;
			obj.UserRoleID = ( obj.UserRoleID ) ? parseInt( obj.UserRoleID ) : 0;
			obj.UserRoleName = ( obj.UserRoleName ) ? obj.UserRoleName : "";
			obj.ExpeditorRoleID = ( obj.ExpeditorRoleID ) ? parseInt( obj.ExpeditorRoleID ) : 0;
			obj.ExpeditorRoleName = ( obj.ExpeditorRoleName ) ? obj.ExpeditorRoleName : "";
			obj.WMMManagerRoleID = ( obj.WMMManagerRoleID ) ? parseInt( obj.WMMManagerRoleID ) : 0;
			obj.WMMManagerRoleName = ( obj.WMMManagerRoleName ) ? obj.WMMManagerRoleName : "";
			obj.MIVQRoleID = ( obj.MIVQRoleID ) ? parseInt( obj.MIVQRoleID ) : 0;
			obj.MIVQRoleName = ( obj.MIVQRoleName ) ? obj.MIVQRoleName : "";
			obj.WFAdminRoleID = ( obj.WFAdminRoleID ) ? parseInt( obj.WFAdminRoleID ) : 0;
			obj.WFAdminRoleName = ( obj.WFAdminRoleName ) ? obj.WFAdminRoleName : "";
			obj.docxForPdfTemplateID = ( obj.docxForPdfTemplateID ) ? parseInt( obj.docxForPdfTemplateID ) : 0;
			obj.feedBackRootFolderID = ( obj.feedBackRootFolderID ) ? parseInt( obj.feedBackRootFolderID ) : 0;
			obj.postAwardRootFolderID = ( obj.postAwardRootFolderID ) ? parseInt( obj.postAwardRootFolderID ) : 0;
			obj.feedBackTemplateID = ( obj.feedBackTemplateID ) ? parseInt( obj.feedBackTemplateID ) : 0;
			obj.ExpeditorRoleName = ( obj.ExpeditorRoleName ) ? obj.ExpeditorRoleName : "";
			obj.routingAttributeName = ( obj.routingAttributeName ) ? obj.routingAttributeName : "";
			obj.UserStepPerformerAttributeName = ( obj.UserStepPerformerAttributeName ) ? obj.UserStepPerformerAttributeName : "";
			obj.UserManagerStepPerformerAttributeName = ( obj.UserManagerStepPerformerAttributeName ) ? obj.UserManagerStepPerformerAttributeName : "";
			obj.IsNegativeAttributeName = ( obj.IsNegativeAttributeName ) ? obj.IsNegativeAttributeName : "";
			obj.ExpeditorAttributeName = ( obj.ExpeditorAttributeName ) ? obj.ExpeditorAttributeName : "";
			obj.WMMManagerAttributeName = ( obj.WMMManagerAttributeName ) ? obj.WMMManagerAttributeName : "";
			obj.docxForPdfTemplateName = ( obj.docxForPdfTemplateName ) ? obj.docxForPdfTemplateName : "";
			obj.feedBackRootFolderName = ( obj.feedBackRootFolderName ) ? obj.feedBackRootFolderName : "";
			obj.postAwardRootFolderName = ( obj.postAwardRootFolderName ) ? obj.postAwardRootFolderName : "";
			obj.feedBackTemplateName = ( obj.feedBackTemplateName ) ? obj.feedBackTemplateName : "";
			obj.PDFReportFileName = ( obj.PDFReportFileName ) ? obj.PDFReportFileName : "";
			obj.MoMFileName = ( obj.MoMFileName ) ? obj.MoMFileName : "";
			obj.ServiceURLForPDFReport = ( obj.ServiceURLForPDFReport ) ? obj.ServiceURLForPDFReport : "";
			obj.ServiceURLForGetRoleOfPosition = ( obj.ServiceURLForGetRoleOfPosition ) ? obj.ServiceURLForGetRoleOfPosition : "";
			obj.PasswordServiceForGetRoleOfPosition = ( obj.PasswordServiceForGetRoleOfPosition ) ? obj.PasswordServiceForGetRoleOfPosition : "";
			obj.LoginServiceForGetRoleOfPosition = ( obj.LoginServiceForGetRoleOfPosition ) ? obj.LoginServiceForGetRoleOfPosition : "";
			obj.FPALAttributeID = ( obj.FPALAttributeID ) ? parseInt( obj.FPALAttributeID ) : 0;
			obj.FPALDescrAttributeID = ( obj.FPALDescrAttributeID ) ? parseInt( obj.FPALDescrAttributeID ) : 0;
			obj.PerformedUserAttributeID = ( obj.PerformedUserAttributeID ) ? parseInt( obj.PerformedUserAttributeID ) : 0;
			obj.PerformedManagerUserAttributeID = ( obj.PerformedManagerUserAttributeID ) ? parseInt( obj.PerformedManagerUserAttributeID ) : 0;
			obj.ContainerFolderName = ( obj.ContainerFolderName ) ? obj.ContainerFolderName : "";
			obj.RejectedUserAttributeName = ( obj.RejectedUserAttributeName ) ? obj.RejectedUserAttributeName : "";
			obj.WFAgreementTypeAttributeName = ( obj.WFAgreementTypeAttributeName ) ? obj.WFAgreementTypeAttributeName : "";
			obj.SNAttributeID = ( obj.SNAttributeID ) ? parseInt( obj.SNAttributeID ) : 0;
			obj.AgreementTypesOnlyExpeditors = ( obj.AgreementTypesOnlyExpeditors ) ? obj.AgreementTypesOnlyExpeditors : "";
			obj.VendorStatusAttributeID = ( obj.VendorStatusAttributeID ) ? obj.VendorStatusAttributeID : "";
			return obj
		},
		saveSettings : function(){
			if( $scope.settings ) {
				
				var newObj = $.extend( true, {}, $scope.settings );
				newObj = $scope.prepareData( newObj );
				
				_.forEach( newObj.nInhClassifications, function( item ) {
					delete item.$$hashKey;
				} );
				_.forEach( newObj.scoreActivities, function( item ) {
					delete item.$$hashKey;
				} );
				_.forEach( newObj.scoreUGActivities, function( item ) {
					delete item.$$hashKey;
					_.forEach( item.groups, function( i ) {
						delete i.$$hashKey;
					} )
				} );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"postpreaward.saveCommonSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "Settings successfuly saved.", "message");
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
		
		changeFeedBackCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.FeedBackCategoryID )
			.then( function( res ){
				$scope.feedBackCatAttrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		
		changeAttributesCategory : function() {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getCategoryAttr( $scope.settings.AttributesCategoryID )
			.then( function( res ){
				$scope.attributesCatAttrsData = res;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		},
		
		addActivity : function() {
			$scope.settings.scoreActivities.push( {} );
			setTimeout( function() { $scope.$apply(); } );
		},
		addNotInhClassification : function() {
			$scope.settings.nInhClassifications.push( {} );
			setTimeout( function() { $scope.$apply(); } );
		},
		delNotInhClassification : function( key ) {
			var row = _.find( $scope.settings.nInhClassifications, { "$$hashKey": key } );
			if( row ) {
				_.remove( $scope.settings.nInhClassifications, { "$$hashKey": key } );
				setTimeout( function(){ 
					$scope.$apply();
				} );
			}
		},
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		initData : function() {
			
			$scope.settings = gvars.commonSettings;
			if( ! $scope.settings.scoreActivities ) {
				$scope.settings.scoreActivities = [];
			}
			
			$scope.settings = $scope.prepareData( $scope.settings );
			
			if( $scope.settings.AttributesCategoryID ) {
				return Promise.all( [$scope.getCategoryAttr( $scope.settings.AttributesCategoryID ),
									$scope.getCategoryAttr( $scope.settings.FeedBackCategoryID )] )
				.spread( function( res, res1 ){
					$scope.attributesCatAttrsData = res;
					$scope.feedBackCatAttrsData = res1;
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function() { $scope.$apply(); } );
				} )
			}
			$timeout( function() { $scope.$apply(); } );
		}
	};
	$scope.delActivity = function( rowkey ) {
		var row = _.find( $scope.settings.scoreActivities, { "$$hashKey": rowkey } );
		if( row ){
			_.remove( $scope.settings.scoreActivities, { "$$hashKey": rowkey } );
		}
		$timeout( function() { $scope.$apply(); } );
	};
	$scope.addRole = function( rowkey ) {
		var row = _.find( $scope.settings.scoreUGActivities, { "$$hashKey": rowkey } );
		if( !row.groups ){
			row.groups = [];
		}
		row.groups.push( {} );
	};
	$scope.deleteGroup = function( rowKey, rKey ) {
		var row = _.find( $scope.settings.scoreUGActivities, { "$$hashKey": rowKey } );
		if( row ) {
			_.remove( row.groups, { "$$hashKey": rKey } );
			setTimeout( function(){ 
				$scope.$apply();
			} );
		}
	};
	$scope.selectGroup = function( key, inArray, _var, dstName ) {
		return app.controllers.mainCtrl.selectGroup( key, inArray, _var, $scope, dstName )
	}
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )