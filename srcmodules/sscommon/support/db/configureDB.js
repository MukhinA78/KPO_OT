function installDBS(){
	var answer = confirm( gv.InstallDB ); 
	if (answer){
		var params = {
			'func':'sscommon.installdbs'
		};
		Promise.resolve(
			jQ.ajax({
				type: 'POST',
				url: urlPrefix,
				data: params
		}) )
		.then( function( res ){
			if( res.ok ) {
				alert( gv.installSuccess );
				window.location.reload();
			} else {
				alert( "Error. " + res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( 'Error: ' + err.message );
			window.location.reload();
		})
	}
}
function dropDBS(){
	var answer = confirm( gv.DropDB );
	if (answer){
		var params = {
			'func':'sscommon.dropdbs'
		};
		Promise.resolve(
			jQ.ajax({
				type: 'POST',
				url: urlPrefix,
				data: params
		}) )
		.then( function( res ){
			if( res.ok ) {
				alert( gv.dropSuccess );
				window.location.reload();
			} else {
				alert( "Error. " + res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( 'Error: ' + err.message );
			window.location.reload();
		})
	}
}