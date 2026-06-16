var app = angular.module('nonifApp', ['MavAngularDirectives']);
app.directive("filesInput", function() {
	return {
		require: "ngModel",
		link: function postLink( scope, elem, attrs, ngModel ) {
			elem.on("change", function(e) {
				var files = elem[0].files;
				ngModel.$setViewValue(files);
			})
		}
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
					'height': ( newValue.h - 310 )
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
		return { 'ok': false, 'mask':mask };
	} else {
		return { 'ok': true, 'mask':mask };
	}
};

app.getSchedule = function( userID, agentID, agentName ) {
	return Promise.resolve( jQ.ajax({
		type: "POST",				
		url: urlPrefix,
		data: {
			"func"		:	"pawdnotificationsadmin.getAgentDataSchedule",
			'agentID'	:	agentID,
			'userID'	:	userID,
			'agentName'	:	agentName
		}
	}) )
	.then( function( res ){
		return res;
	})
};

app.controller('mainCtrl', function( $scope, $http, $q ) {
	// http://javascript.ru/forum/angular/38478-ng-include-ili-ng-transclude-dlya-vyborochnogo-pokaza-kontenta.html
	agentsData =_.sortByAll( agentsData, ['description'] );
	$scope.agentsData = agentsData;
	$scope.currentAgentId = null;
	$scope.includedPartial = null;	
	$scope.changeAgent = function() {
		var params = {
			'func'	:	'pawdnotificationsadmin.getAgentDetails',
			agentId	:	$scope.currentAgentId
		};
		$scope.modalScope.loading( "Waiting..." );
		Promise.resolve(
			jQ.ajax({
				type: 'POST',
				url: PAWDNOTIFICATIONS_GV.urlPrefix,
				data: params
		}) )
		.then( function( res ){
			if( res.ok ) {
				app.currentAgent = res.data;
				var partial = res.data.name;
				$scope.includedPartial = imgPrefix + "pawdnotifications/notificationsettings/agentsPartial/" + partial + "/" + partial + ".html"
				$scope.modalScope.close();
				setTimeout( function(){ $scope.$apply(); }, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error" );
		})
	}
})