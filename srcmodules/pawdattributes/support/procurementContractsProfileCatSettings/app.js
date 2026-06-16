var app = angular.module('App', ['MavAngularDirectives']);
/*
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {	  
				 return {
					 'width': '100%',
					 'height': ( newValue.h - 290 ),
				 };
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});
*/
app.makeMask = function ( nMask, mask ) {	
	var outMask = {};
	var n;
	for ( n = 0; n <= ( nMask - 1 ); n++ ){
		if ( ( mask & 1 ) != 0 ) {
			outMask[  n.toString() ] = true;
		}	
		mask = mask >> 1;
	}
	return outMask;
};

app.crackMask = function( m ) {
	var	mask = 0;
	_.forIn( m, function( val, key ) {
		if( val ){
			mask = mask | ( 1 << key );
		}
	});
	if ( mask == 0 ) {
		return { 'ok' : false, 'mask' : mask };
	} else {
		return { 'ok' : true, 'mask' : mask };
	}
};

app.controller('mainCtrl', function( $scope, $timeout ) {
	$scope.tr = translates;
	$scope.existsClassifications = existsClassifications;
	$scope.existsCategories = existsCategories;
	$scope.emailTemplatesData = emailTemplatesData;
	$scope.settings = null;
	$scope.VendorFieldDisabled = false;
	$scope.ContractFieldDisabled = false;
	
	$scope.getDictionaryFields = function( dID, tName ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"kpodictionaries.GetDictionaryFieldsNA",
				'DictID'	:	dID
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				return res.attrsStructure;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	$scope.changeAttribute = function( key ) {
		var obj = _.find( $scope.settings.eTemplate["AttrsInCategory" + key ], { "ID":$scope.settings.eTemplate['Attribute' + key + 'Attr']} );
		if( obj && obj['Type'] == 600 ) {
			return $scope.getDictionaryFields( obj.DictionaryID, obj.DictionaryTableName )
			.then( function( res ) {
				$scope.settings.eTemplate['FieldsInAttribute' + key] = res;
				$scope.settings.eTemplate['Attribute' + key + 'Field'] = null;
				$scope[key + 'FieldDisabled'] = false;
			} )
			.caught( function( err ) {
				$scope.settings.eTemplate['Attribute' + key + 'Field'] = null;
				$scope[ key +'FieldDisabled'] = true;
				throw new Error( err.message );
			} ) 
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		} else {
			$scope.settings.eTemplate['Attribute' + key + 'Field'] = null;
			$scope[ key + 'FieldDisabled'] = true;
		}
	};	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	
	$scope.changeETCategory = function( key, changeField ) {
		return $scope.getAttrsOfCategory( $scope.settings.eTemplate["Category" + key + "Attr"] )
		.then( function( data ) {		
			$scope.settings.eTemplate["AttrsInCategory" + key ] = data;
			return true;
		} )
		.caught( function( err ) {
			throw new Error( err.message );
		} )
		.finally( function() {
			if( changeField ) {
				$scope.settings.eTemplate['Attribute' + key + 'Field'] = null;
			}
			$scope[ key + 'FieldDisabled' ] = true;
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.runAgentNow = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.runProcurementContractsProfileCatAgent"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", $scope.tr.agentRunSuccess, "message");
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.init = function() {
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting...");
		$scope.settings = {
			isTestDisabled : ( settings && settings.isTestDisabled ) ? settings.isTestDisabled : (  settings && settings.testUsers && settings.testUsers.length > 0 ) ? false : true,
			isTest : ( settings && settings.isTest ) ? settings.isTest : false,
			testUsers : ( settings && settings.testUsers ) ? settings.testUsers : [],
			ContractDistributionAdministrationICPClass : ( settings && parseInt( settings.ContractDistributionAdministrationICPClass, 10 ) ) ? parseInt( settings.ContractDistributionAdministrationICPClass, 10 ) : null,
			CategoryProcurementContractsProfile : ( settings && parseInt( settings.CategoryProcurementContractsProfile, 10 ) ) ? parseInt( settings.CategoryProcurementContractsProfile, 10 ) : null,
			attributesListOfCategoryProcurementContractsProfile : [],
			AttributeProcurementContractsProfile : ( settings && parseInt( settings.AttributeProcurementContractsProfile, 10 ) ) ? parseInt( settings.AttributeProcurementContractsProfile, 10 ) : null,
			AttributeDocuments : ( settings && parseInt( settings.AttributeDocuments, 10 ) ) ? parseInt( settings.AttributeDocuments, 10 ) : null,
			AttributeDistributionGroups : ( settings && parseInt( settings.AttributeDistributionGroups, 10 ) ) ? parseInt( settings.AttributeDistributionGroups, 10 ) : null,
			BWPRClassification : ( settings && parseInt( settings.BWPRClassification, 10 ) ) ? parseInt( settings.BWPRClassification, 10 ) : null,
			agentEnabled : ( settings && settings.agentEnabled ) ? settings.agentEnabled : false,
			DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
			HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
			MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 ),
			asAfterCreate : ( settings && settings.asAfterCreate ) ? settings.asAfterCreate : false,
			asAgent : ( settings && settings.asAgent ) ? settings.asAgent : false,
			emailTemplateID : ( settings && settings.emailTemplateID ) ? settings.emailTemplateID : null,
			serverName : ( settings && settings.serverName ) ? settings.serverName : null,
			senderAddress : ( settings && settings.senderAddress ) ? settings.senderAddress : null,
			senderCurrentUser : ( settings && settings.senderCurrentUser ) ? settings.senderCurrentUser : false,
			eTemplate: {
				CategoryContractAttr: ( settings && settings.eTemplate && settings.eTemplate.CategoryContractAttr ) ? settings.eTemplate.CategoryContractAttr : null,
				AttributeContractAttr: ( settings && settings.eTemplate && settings.eTemplate.AttributeContractAttr ) ? settings.eTemplate.AttributeContractAttr : null,
				AttributeContractField: ( settings && settings.eTemplate && settings.eTemplate.AttributeContractField ) ? settings.eTemplate.AttributeContractField : null,
				CategoryVendorAttr: ( settings && settings.eTemplate && settings.eTemplate.CategoryVendorAttr ) ? settings.eTemplate.CategoryVendorAttr : null,
				AttributeVendorAttr: ( settings && settings.eTemplate && settings.eTemplate.AttributeVendorAttr ) ? settings.eTemplate.AttributeVendorAttr : null,
				AttributeVendorField: ( settings && settings.eTemplate && settings.eTemplate.AttributeVendorField ) ? settings.eTemplate.AttributeVendorField : null,
				CategoryRequisitionAttr: ( settings && settings.eTemplate && settings.eTemplate.CategoryRequisitionAttr ) ? settings.eTemplate.CategoryRequisitionAttr : null,
				AttributeRequisitionAttr: ( settings && settings.eTemplate && settings.eTemplate.AttributeRequisitionAttr ) ? settings.eTemplate.AttributeRequisitionAttr : null,
				//CategoryAssignedBuyerAttr: ( settings && settings.eTemplate && settings.eTemplate.CategoryAssignedBuyerAttr ) ? settings.eTemplate.CategoryAssignedBuyerAttr : null,
				//AttributeAssignedBuyerAttr: ( settings && settings.eTemplate && settings.eTemplate.AttributeAssignedBuyerAttr ) ? settings.eTemplate.AttributeAssignedBuyerAttr : null,
				linksType: ( settings && settings.eTemplate && settings.eTemplate.linksType ) ? settings.eTemplate.linksType : null,
				htmlTemplate: ( settings && settings.eTemplate && settings.eTemplate.htmlTemplate ) ? settings.eTemplate.htmlTemplate : null,
				reportLink: ( settings && settings.eTemplate && settings.eTemplate.reportLink ) ? settings.eTemplate.reportLink : null,
				reportTag:	( settings && settings.eTemplate && settings.eTemplate.reportTag ) ? settings.eTemplate.reportTag : null,
				ContractTypes: ( settings && settings.eTemplate && settings.eTemplate.ContractTypes ) ? settings.eTemplate.ContractTypes : null,
				AdditionalMailboxes:	( settings && settings.eTemplate && settings.eTemplate.AdditionalMailboxes ) ? settings.eTemplate.AdditionalMailboxes : null
			}
		};
		if( $scope.settings && $scope.settings.CategoryProcurementContractsProfile ) {
			$scope.getAttrsOfCategory( $scope.settings.CategoryProcurementContractsProfile )
			.then( function( data ) {
				$scope.settings.attributesListOfCategoryProcurementContractsProfile = data;
				return Promise.map( ["Contract", "Vendor", "Requisition"/*, "AssignedBuyer"*/], function( item  ) { 
					return $scope.changeETCategory( item, false )
				} )
				.then( function() {
					return Promise.map( ['Vendor', 'Contract'], function( key ) {
						var obj = _.find( $scope.settings.eTemplate["AttrsInCategory" + key ], { "ID":$scope.settings.eTemplate['Attribute' + key + 'Attr'] } );
						if( obj && obj['Type'] == 600 ) {
							return $scope.getDictionaryFields( obj.DictionaryID, obj.DictionaryTableName )
							.then( function( res ) {
								$scope.settings.eTemplate['FieldsInAttribute' + key] = res;
								$scope[key + 'FieldDisabled'] = false;
								return true;
							} )
						} else {
							$scope[ key + 'FieldDisabled'] = true;
							$scope.settings.eTemplate['Attribute' + key + 'Field'] = null;
							return null;
						}
					})
				} )
			} )
			.caught( function( err ) {
				$scope.isError = true;
				//$scope.settings.eTemplate['AttributeVendorField'] = null;
				//$scope.VendorFieldDisabled = true;
				$scope.modalScope.alert( "Error", err.message, "error");	
			} )
			.finally( function() {		
				if( !$scope.isError ) {
					$scope.modalScope.close();
				}
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			$scope.modalScope.close();
		}
	};
	
	$scope.changeCategoryProcurementContractsProfile = function( cat ) {
		return $scope.getAttrsOfCategory( cat )
		.then( function( data ) {
			$scope.settings.attributesListOfCategoryProcurementContractsProfile = data;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.ActionMethodChange = function( method ) {
		if( method == 'agent' ) {
			if( $scope.settings.asAgent ){
				$scope.settings.asAfterCreate = false;
			} else {
				$scope.settings.asAfterCreate = true;
			}
		}
		if( method == 'after' ) {
			if( $scope.settings.asAfterCreate ) {
				$scope.settings.asAgent = false;
			} else {
				$scope.settings.asAgent = true;
			}
		}
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9015,
				'userID'	:	1000,
				'agentName'	:	'procurementContractsProfileCatAgent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.settings.agentEnabled )?1:0
			}
		} ) )
		.then( function( res ) {
			return res;
		} )
	};
	
	$scope.saveSettings = function() {
		$scope.modalScope.loading( "Waiting...");
		var	savedData = {};
		var newObj = $.extend( true, {}, $scope.settings );
		if( newObj[ 'attributesListOfCategoryProcurementContractsProfile' ] || newObj[ 'attributesListOfCategoryProcurementContractsProfile' ] === null) {
			delete newObj[ 'attributesListOfCategoryProcurementContractsProfile' ];
		}
		if( newObj.DMask ) {
			newObj.DMask = app.crackMask( newObj.DMask ).mask;
		}
		if( newObj.HMask ) {
			newObj.HMask = app.crackMask( newObj.HMask ).mask;
		}
		if( newObj.MMask ) {
			newObj.MMask = app.crackMask( newObj.MMask ).mask;
		} 
		//if( newObj.eTemplate && newObj.eTemplate.AttrsInCategoryAssignedBuyer ) {
		//	delete newObj.eTemplate["AttrsInCategoryAssignedBuyer"];
		//}
		if( newObj.eTemplate && newObj.eTemplate.AttrsInCategoryRequisition ) {
			delete newObj.eTemplate["AttrsInCategoryRequisition"];
		}
		if( newObj.eTemplate && newObj.eTemplate.AttrsInCategoryVendor ) {
			delete newObj.eTemplate["AttrsInCategoryVendor"];
		}
		if( newObj.eTemplate && newObj.eTemplate.AttrsInCategoryContract ) {
			delete newObj.eTemplate["AttrsInCategoryContract"];
		}
		if( newObj.eTemplate && newObj.eTemplate.FieldsInAttributeVendor ) {
			delete newObj.eTemplate["FieldsInAttributeVendor"];
		}
		if( newObj.eTemplate && newObj.eTemplate.FieldsInAttributeContract ) {
			delete newObj.eTemplate["FieldsInAttributeContract"];
		}
		if( newObj.eTemplate && newObj.eTemplate.AttrsInCategoryContract ) {
			delete newObj.eTemplate["AttrsInCategoryContract"];
		}
		var tUsers = [];
		if( newObj.testUsers && newObj.testUsers.length > 0 ) {
			_.forEach( newObj.testUsers, function( tu ) {
				
				if( tu['$$hashKey'] ) {
					delete tu['$$hashKey'];
				}
				if ( tu.id ){
					tUsers.push( tu );
				}
			} );
		};
		newObj.testUsers = tUsers;
		if( newObj['testUsers'] && newObj.testUsers.length == 0 ) {
			newObj.isTest = false;
		};
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.saveProcurementContractsProfileCatSettings",
				"data"	:	JSON.stringify( newObj )
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
				.then( function( res1 )  {
					if( res.ok ) {
						$scope.modalScope.alert( "Message", translates.successfullySaved, "message");
						//window.location.reload();
					} else {
						throw new Error( res.errMsg );
					}
				} )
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
	};
	
	$scope.showLog = function(){
		window.location.href = urlPrefix + "?func=pawdatrributesadmin.ShowLog";
	};
	
	$scope.showMailContractLog = function(){
		window.location.href = urlPrefix + "?func=pawdatrributesadmin.showMailContractLog";
	};
	
	$scope.showUnSubsciberUsersList = function(){
		window.location.href = urlPrefix + "?func=pawdatrributesadmin.showUnSubsciberUsersList";
	};
	
	$scope.deleteTestUser = function( key ) {
		var obj = _.find( $scope.settings['testUsers'], { "$$hashKey" : key } );
		if( obj ) {
			_.remove( $scope.settings['testUsers'], { "$$hashKey" : key } );
			if( $scope.settings['testUsers'].length <= 0 ) {
				$scope.settings.isTestDisabled = true;
				$scope.settings.isTest = false;
			}
			setTimeout( function() { $scope.$apply(); } );
		}
	};
	
	$scope.selectTestUser = function( key ) {
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + $scope.tr.SelectUser +
					"&NoGroups=TRUE" + 
					"&formname=procurementContractsProfileCatSettings" +
					"&fieldprefix=newUser",
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							//clearInterval( $scope.eventInterval );
							var obj = _.find( $scope.settings['testUsers'], { "$$hashKey" : key } );
							if( obj ) {
								var	val	=	$("#newUser_ID").val(),
									name	=	$("#newUser_Name").val();
								obj["id"] = val;
								obj["name"] = name;
								$("#newUser_ID").val( null );
								$("#newUser_Name").val( null );
								setTimeout(function(){ $scope.$apply(); });
							}
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch ( e ) {
						if( console ) {
							console.log( e );
						}
					}
					wPopUpWindow = null;
				}, 300 );
			}
		}
	};
	
	$scope.addUserForTest = function() {
		if( !$scope.settings['testUsers'] ) {
			$scope.settings['testUsers'] = [];
		}
		$scope.settings['testUsers'].push( {
			id: null,
			name: null,
		} );
		$scope.settings.isTestDisabled = false;
		setTimeout(function(){ $scope.$apply(); });
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
});