function GetOTCSTicket(){
	
	return Promise.resolve( $.ajax( {
			url: gvars.url + "/api/v1/auth",
			type: "POST",
			contentType: "application/x-www-form-urlencoded",
			data:{ username: "WF-BATCH", password:"SAPSync162#"},
	} ) )
	.then( function( res ) {
		console.log( res )
	} )
	.catch(function(err) {
		console.log('Error: ',err.message );
	});
};

function runMigrate() {
	
	var fileEl =document.getElementById( "uploadedFile" );
	var files = fileEl.files;
	
	var formData = new FormData();
	formData.append( "func", "kpofin.uploadFixLocationFile" );
	formData.append( "file", files[0] );
	return Promise.resolve( $.ajax({
		type: "POST",
		url: gv.urlPrefix,
		processData: false,
		contentType: false,
		data: formData
	}) )
	.then( function( res ) {
		if( res.ok ) {
			
			alert( "Successfully finished." );
		} else {
			
			alert( "Finished with errors." );
		}
		scope.modalScope.close();
		return;
	} )
	.throw( function( err ) {
		
		alert( "Finished with errors: ", err.message );
	} )
};