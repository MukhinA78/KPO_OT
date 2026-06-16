var app = angular.module('myApp', ['MavAngularDirectives'] );
app.filter("toArray", function(){
	return function(obj) {
		var result = [];
		angular.forEach(obj, function(val, key) {
			result.push(val);
		});
		return result;
	};
});
app.controller('customersCtrl', function($scope, $http, $q ) {
	$scope.names = dbData.data;
	$scope.scriptsPath = dbData.scriptsFolderPath;
	$scope.runScriptObject = function( scriptName, scriptsPath, obj ){
		var params = {
			'func'			:'sscommon.runSQLScript',
			'scriptName'	: scriptName,
			'scriptsPath'	: scriptsPath
		};
		
		Promise.resolve(
			$.ajax({
				type: 'POST',
				url: urlPrefix,
				data: params
		}) )
		.then( function( data ){
			if( data.OK ) {
				window.location.reload();
			} else {
				alert( 'Error: ' + data.errMsg );
			}
		})
		.caught( function( err ) {
			alert( 'Error: ' + err.message );
		})
	}
});