var app = angular.module('myApp', ['MavAngularDirectives']);
app.controller('customersCtrl', function($scope, $http, $q ) {
	$scope.names = dbData.data;
	$scope.scriptsPath = dbData.scriptsFolderPath;
	$scope.runScriptObject = function( scriptName, scriptsPath, obj ){
		$scope.modalScope.loading( "Waiting...");
		var params = {
			'func'			:'sscommon.runSQLScript',
			'scriptName'	: scriptName,
			'scriptsPath'	: scriptsPath
		}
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
				throw new Error( 'Error: ' + data.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert( "", err.message, "error");
		})
	};
	$scope.installDBS = function(){
		$scope.modalScope.confirm( "", gv.InstallDB, "quest")
		.then( function( res ) {
			if( res ) {
				var params = {
					'func':'kponotificationsadm.installdbs'
				};
				$scope.modalScope.loading( "Waiting...");
				Promise.resolve(
					$.ajax({
						type: 'POST',
						url: urlPrefix,
						data: params
				}) )
				.then( function( res ){
					if( res.ok ) {
						window.location.reload();
					} else {
						throw new Error( 'Error: ' + res.errMsg );
					}
				})
				.caught( function( err ) {
					$scope.modalScope.alert( "", err.message, "error");
				})
			}
		} )
	}
	$scope.dropDBS = function(){
		$scope.modalScope.confirm( "", gv.DropDB, "quest")
		.then( function( res ) {
			if( res ) {
				var params = {
					'func':'kponotificationsadm.dropdbs'
				};
				$scope.modalScope.loading( "Waiting...");
				Promise.resolve(
					$.ajax({
						type: 'POST',
						url: urlPrefix,
						data: params
				}) )
				.then( function( res ){
					if( res.ok ) {
						window.location.reload();
					} else {
						throw new Error( 'Error: ' + res.errMsg );
					}
				})
				.caught( function( err ) {
					$scope.modalScope.alert( "", err.message, "error");
				})
			}
		} )
	}
});