app.controller( 'commandCtrl', function($scope, $http, $q ) {
	$scope.installDBS = function( scope ){
		return scope.modalScope.confirm("",  PAWDNOTIFICATIONS_GV.InstallDB, "quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			$scope.modalScope.loading( "Please, wait." );
			var params = {
				'func':'pawdnotificationsadmin.installdbs'
			};
			return Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.close();
					return scope.modalScope.alert( "", PAWDNOTIFICATIONS_GV.installSuccess, "message" )
					.then( function() {
						window.location.reload();
					} )
				} else {
					throw new Error( res.errMsg );
				}
			})
		} )
		.caught( function( err ) {
			scope.modalScope.alert("Error",err.message, "error" )
		} )
	};
	
	$scope.dropDBS = function( scope ){
		return scope.modalScope.confirm("",  PAWDNOTIFICATIONS_GV.DropDB,"quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			var params = {
				'func':'pawdnotificationsadmin.dropdbs'
			};
			$scope.modalScope.loading( "Please, wait." );
			Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.close();
					return scope.modalScope.alert( "", PAWDNOTIFICATIONS_GV.dropSuccess, "message" )
					.then( function() {
						window.location.reload();
					} )
				} else {
					throw new Error( res.errMsg );
				}
			})
			.caught( function( err ) {
				scope.modalScope.alert("Error",err.message, "error" );
			})
		} );
	}
});