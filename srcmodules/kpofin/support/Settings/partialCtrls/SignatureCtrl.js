app.controller( 'SignatureCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['SignatureCtrl'] = $scope;
	app.controllers['SignatureCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		settings:{
			mapRows: []
		},
		wPopUpWindow : null,
		
		selectUser : function( row, inArray, varName ) {
			let res = app.controllers.mainCtrl.selectUser( row, inArray, varName, $scope, row, "user");
			console.log(res);
			return res;
		},
		
		selectImg : function( key ){
			$('#' + key +'_img').click();
		},
		
		setImg : function( key ) {
			var file = $('#' + key + '_img')[0].files[0];
			if( file ){
				$scope.uploadAlertImg( key, file )
				.then( function( res ) {
					
					var row;
					if( res.key ) {
						row = _.find( $scope.settings.mapRows, { "$$hashKey": res.key } );
						if( row ) {
							row.signatureImg = "data:" + res.fileType + ";base64," + res.data;
						}
					}
					setTimeout( function(){ $scope.$apply(); } );
				} )
			} else {
				$scope.modalScope.alert( "Error", $scope.tr.fileIsNotSelect, "error" );
			}
		},
		
		uploadAlertImg : function( key, file ) {
			
			$scope.modalScope.loading( "Waiting..." );
			var formData = new FormData();
			// add assoc key values, this will be posts values
			formData.append("file", file, file.name);
			formData.append("upload_file", true);
			formData.append("rowKey", key);
			formData.append("fileType", file.type);
			formData.append('func', 'pawdnotificationsadmin.uploadAlertImg');
			
			return Promise.resolve( $.ajax({
				type: "POST",		
				url: gvars.url,
				data		:	formData
				,processData: false
				,contentType: false
				
			}) )
			.then( function( res ){
				if( res.ok ) {	
					$scope.modalScope.close();
					return res
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		},
		
		addSignature : function() {
			
			$scope.settings.mapRows.push({
				userID: null,
				userName: null,
				signatureImg: null})
		},
		
		init : function() {
			$scope.initData();
			setTimeout( function() { $scope.$apply(); } );
		},
		
		saveSettings : function() {
			
			var i, newObj = $.extend( true, {}, $scope.settings );
			for( i = 0; i < newObj.mapRows.length; i++ ){
				if( newObj.mapRows[ i ][ '$$hashKey' ] ) {
					delete newObj.mapRows[ i ][ '$$hashKey' ];
				}
			};
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data : {
					"func"	:	"kpofin.SaveSignaturesSettings",
					"data"	:	JSON.stringify( newObj.mapRows )
				}
				
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
					return res
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		},
		
		initData : function() {
			if( $scope.settings.mapRows.length <= 0 ){
				$scope.modalScope.loading( "Waiting..." );
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gvars.url,
					data : {
						"func"	:	"kpofin.getSignaturesSettings"
					}
					
				}) )
				.then( function( res ){
					if( res.ok ) {
						var i
						for( i of res.data ) {
							$scope.settings.mapRows.push( {
								userID: i.UserID,
								userName: i.UserName,
								signatureImg: i.SignatureImg,
								UserDeleted: i.UserDeleted
							} );
						}
						$scope.modalScope.close();
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function(){ $scope.$apply(); } );
				} )
			}
		}
	};
	
	$scope.deleteRow = function( key ) {
		var row = _.find( $scope.settings.mapRows, { "$$hashKey": key } );
		if( !row ) {
			return
		}
		var userID = row.userID;
		
		row = _.remove( $scope.settings.mapRows, { "$$hashKey":key } );
			
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: gvars.url,
			data : {
				"func"		:	"kpofin.delSignatureForUser",
				"userID"	:	userID
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.close();
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )