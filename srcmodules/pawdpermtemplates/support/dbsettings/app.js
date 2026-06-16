app.controller( 'commandCtrl', function($scope, $http, $q ) {
	$scope.installDBS = function( scope ){
		return scope.modalScope.confirm("", gv.InstallDB, "quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			$scope.modalScope.loading( "Please, wait." );
			var params = {
				'func':'pawdpermtemplatesadmin.installdbs'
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
					return scope.modalScope.alert( "",gv.installSuccess, "message" )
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
	}
	$scope.dropDBS = function( scope ){
		
		return scope.modalScope.confirm("", gv.DropDB,"quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			var params = {
				'func':'pawdpermtemplatesadmin.dropdbs'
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
					return scope.modalScope.alert( "",gv.dropSuccess, "message" )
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