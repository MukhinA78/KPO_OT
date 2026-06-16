var app = angular.module('permApp', []);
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
				'height': (newValue.h - 270)
			};
		};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
} );
app.controller('mainCtrl', function($scope, $http, $q ) {
	$scope.categoriesList = ( gv.categoriesList && gv.categoriesList.OK )?gv.categoriesList.value:[];
	$scope.classificationsList = ( gv.classificationsList )?gv.classificationsList:[];
	$scope.deletedDefAttrCategoryAttributeList = [];
	$scope.settings = {};
	$scope.settings.deletedCategory = null;
	$scope.settings.deletedDefAttrCategory = null;
	$scope.settings.deletedDefAttrCategoryAttribute = null;
	$scope.settings.deletedDefAttrValue = null;
	$scope.settings.PRC_TASK_FORCE_TEAM_GroupID = null;
	$scope.settings.PRC_TASK_FORCE_TEAM_GroupName = null;
	$scope.wPopUpWindow  = null;
	$scope.eventInterval = null;
	
	if( gv.initSettings ) {
		$scope.settings = gv.initSettings;
	}
	
	$scope.testCall = function() {
		
		console.log($scope.settings.testNodeID, $scope.settings.testRequisitionNumber, $scope.settings.testLogins);
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		var dataObj = ($scope.settings.testNodeID) ? 		{
						'nodeID':	$scope.settings.testNodeID,
						'requisitionNumber':	$scope.settings.testRequisitionNumber,
						'logins':	$scope.settings.testLogins
					} : {
						'requisitionNumber':	$scope.settings.testRequisitionNumber,
						'logins':	$scope.settings.testLogins
					}
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix + "/api/v2/kpointegration/setPermissionsBuyer",
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
			,data: dataObj
		} ) )
		.then( function( res ){
			if( res.results.ok ) {
				$('#testCallRes').html("Success");
				return res;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$('#testCallRes').html((err.message)?err.message:err.responseJSON.error);
		})
		.finally(function() {
			setTimeout( function() { $scope.$apply(); } );
				$('#fade_load').css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut(1);
		})
	}
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				'func'	:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
			}
		} ) )
		.then( function( res ){
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	};
	$scope.categoryChange = function( prefix, catId ) {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return $scope.getAttrsOfCategory( catId )
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			$scope.settings[prefix + "AttributeList"] = res;
			$scope.settings[prefix + "Attribute"] = null;
		} )
		.caught( function( err ) {
			alert( err.message );
		} )
		.finally( function(){
			setTimeout( function() { $scope.$apply(); } );
			$('#fade_load').css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut(1);
		} );
	};
	$scope.selectRtftGroup = function() {
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
			$scope.wPopUpWindow = window.open( gv.urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + gv.selectGroup + 
					"&NoUsers=TRUE" + 
					"&formname=settingsForm" + 
					"&fieldprefix=rtftGroup", 
					'',
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							var	val		=	$("#rtftGroup_ID").val(),
								name	=	$("#rtftGroup_Name").val();
							window.clearInterval( $scope.eventInterval );
							$scope.settings.PRC_TASK_FORCE_TEAM_GroupID = val;
							$scope.settings.PRC_TASK_FORCE_TEAM_GroupName = name
			setTimeout( function() { $scope.$apply(); } );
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
	$scope.saveSettings = function() {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"		:	"pawdadminpatches.savePermBuerAndPRCTASKFORTEAM",
				'settings'	:	JSON.stringify( $scope.settings )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			alert( err.message );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		})
	}
});