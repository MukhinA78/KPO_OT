var app = angular.module('aksPrcCopyBWPRSettingsApp', ['MavAngularDirectives']);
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
					 'height': ( newValue.h - 270 ),
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function( e ){
			scope.$apply();
		});
	};
});
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	$scope.dataChange = false;
	$scope.wPopUpWindow = null;
	$scope.eventInterval = null;
	$scope.isConfirm = true;
	$scope.existsCategories = existsCategories;
	$scope.existsClassifications = existsClassifications;
	$scope.modalScope = null;
	$scope.settings = {
		permitedCategory:null,
		DualBindersGroupID:null,
		DualBindersGroupName:null,
		templateID:null,
		templateName:null,
		requsitionCNPAttributeId:null,
		requsitionCNPCategoryId:null,
		requsitionPBDPAttributeId:null,
		requsitionPBDPCategoryId:null,
		prNameCNPAttributeId:null,
		prNameCNPCategoryId:null,
		prAssBuyerCNPCategoryId:null,
		prAssBuyerCNPAttributeId:null
	};
	$scope.requsitionCNPAttributes = [];
	$scope.requsitionPBDPAttributes = [];
	$scope.prNameCNPAttributes = [];
	$scope.prAssBuyerCNPAttributes = [];
	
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
	$scope.changeAttribute = function( key ) {
		$scope.dataChange = true;
	};
	$scope.changePermitedCategory = function() {
		$scope.dataChange = true;
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	$scope.changeCategory = function( key, value ) {
		return $scope.getAttrsOfCategory( value )
		.then( function( data ) {
			$scope.dataChange = true;
			$scope[key + "Attributes"] = data;
			return true
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( translates.message, err.message, "error") 
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	$scope.templateClick = function( prefix ) {
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + translates.selectFolder + 
					"&selectScreen=%7B848%7D" + 
					"&formname=settingsForm" + 
					"&objId=" + templatesVolume.toString() + 
					"&fieldprefix=" + prefix, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Path").val();
							if( val && name ) {
								if( !$scope.settings ) {
									$scope.settings = {};
								}
								$scope.settings['templateID'] = val;
								$scope.settings['templateName'] = name;
								$scope.dataChange = true;
								$("#" + prefix + "_ID").val( null );
								$("#" + prefix + "_Path").val( null );
					 		}   	
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
							setTimeout(function(){ $scope.$apply(); });
						}
					}
					catch (e) {
					}
				}, 300);
			}
		} else {
			$scope.modalScope.alert( translates.message, "Window already open.", "message")
		}
	};
	$scope.DualBindersGroupClick = function( prefix ) {
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + translates.selectGroup + 
					"&NoUsers=TRUE" +
					"&formname=settingsForm" +
					"&fieldprefix=" + prefix,
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Name").val();
							if( !$scope.settings ) {
								$scope.settings = {};
							}
							if( val && name ) {
								$scope.settings['DualBindersGroupID'] = val;
								$scope.settings['DualBindersGroupName'] = name;
								$("#" + prefix + "_ID").val( null );
								$("#" + prefix + "_Name").val( null );
								$scope.dataChange = true;
							}
							setTimeout(function(){ $scope.$apply(); });
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch ( e ) {
						$scope.modalScope.alert( translates.message, e.message, "error")
					}
					wPopUpWindow = null;
				}, 300 );
			}
		} else {
			$scope.modalScope.alert( translates.message, "Window already open.", "message")
		}
	};	
	$scope.saveSettings = function() {
		$scope.modalScope.confirm( translates.message, translates.areYouSure, "quest")
		.then( function( res ) {
			if( res ) {
				return Promise.resolve( $.ajax({
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"pawdatrributesadmin.saveAksPrcCopyBWPRSettings",
						'data'	:	JSON.stringify( $scope.settings )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( translates.message, translates.saveSuccess, "message");
					} else {
						if( res.errMsg ) {
							throw new Error( res.errMsg );
						}
					}
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( translates.message, err.message, "error");	
		} )
	};
	
	$scope.init = function() {
		$scope.settings = settings;
		$scope.isError = false;
		if( $scope.settings ) {
			$scope.modalScope.loading( "Waiting...");
			return Promise.map( [ {	
						id:( $scope.settings && $scope.settings['requsitionCNPCategoryId'] )?$scope.settings.requsitionCNPCategoryId:null,
						key:'requsitionCNP'
					},{
						id:( $scope.settings && $scope.settings['prNameCNPCategoryId'] )? $scope.settings.prNameCNPCategoryId:null,
						key:'prNameCNP'
					},{
						id:( $scope.settings && $scope.settings['requsitionPBDPCategoryId'] )? $scope.settings.requsitionPBDPCategoryId:null,
						key:'requsitionPBDP'
					},{
						id:( $scope.settings && $scope.settings['prAssBuyerCNPCategoryId'] )? $scope.settings.prAssBuyerCNPCategoryId:null,
						key:'prAssBuyerCNP'
					}
				], function( cat ){
				return $scope.getAttrsOfCategory( cat.id )
				.then( function( data ) {
					$scope[cat.key + "Attributes"] = data;
				})
			})
			.caught( function( err ) {
				$scope.isError = true;
				$scope.modalScope.alert( translates.message, err.message, "error");	
			} )
			.finally( function() {
				if( !$scope.isError ) {
					$scope.modalScope.close();
				}
				setTimeout(function(){ $scope.$apply(); });
			} )	
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
