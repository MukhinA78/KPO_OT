var MsgConfirm = function(message, hideb, calback) {
	ssFunc__ShowModalPopUp(500, 'popup_name', messagesObj.warning, message, hideb, calback);
}; 
var app = angular.module('myApp', []);
app.controller('settingsCtrl', function($scope, $http, $q ) {
	
	//$scope[valueFolderModel] = settings.attachmentsFolderID;
	$scope.constants = settings.Constants;
	$scope.existsClassifications = existsClassifications;
	var json = JSON.stringify( $scope.appdata, function( key, value ) {
		if( key === "$$hashKey" ) {
			return undefined;
		}
		return value;
	});
	$scope.deleteSettings = function() {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdadminpatches.deleteConstantsSettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( messagesObj.error + ':' + err.message );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		});
	};
	$scope.saveSettings = function() {
		var savedSettings = angular.copy( $scope.constants );
		_.forEach( savedSettings, function( val ) {
			if( val['$$hashKey'] ) {
				delete val['$$hashKey']
			}
			if( val['value'] ) {
				val['value'] = parseInt( val['value'], 10 );
			}
		} );
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdadminpatches.saveConstantsSettings",
				'settings'	:	JSON.stringify( savedSettings )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( messagesObj.error + ':' + err.message );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		});
	}
});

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
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
});