app.factory('WFController', ['$http', '$timeout', function() {
	
	function Model( data ) {
		if ( data ) {
			this.setData( data );
		}
	};
	
	Model.prototype = {
		
		taskDone : function( workID, subWorkID, taskID, action, disposition ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "kpowfextention.taskDone",
					"workID": workID,
					"subWorkID": subWorkID,
					"taskID": taskID,
					"xAction": action,
					"Disposition": disposition
				}
			} ) )
			.then( function( res ) {
				
				if( res.ok ) {
					return Promise.resolve( res );
				} else {
					
					throw new Error( res.errMsg )
				}
			} )
		},
		
		startFillDDMProcessWF : function( appScope ) {
			
			let pn = appScope.directivesScopes.ddmListScope.selectedRow.ProjectName.value;
			return appScope.startDDMWFDialog.show( pn, appScope )
			.then( function( res ) {
				if( res.ok ) {
					appScope.startDDMWFDialog.closeWindow();
				}
				return Promise.resolve( res );
			} )
		},
		
		getDDMWFTaskData : function( workID, subWorkID, taskID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"			:	"ddcatalog.getDDMWFTaskData",
					"workID"	:	workID,
					"subWorkID"	:	subWorkID,
					"taskID"	:	taskID
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		startWF : function( data, ctrlWfName, ddmID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"			:	"ddcatalog.startDDMWF",
					"disciplines"	:	JSON.stringify( data ),
					"ctrlWfName"	:	ctrlWfName,
					"DDMID"			:	ddmID
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		getUserTasks : function( appScope ) {
			
			let pn = appScope.directivesScopes.ddmListScope.selectedRow.ProjectName.value;
			appScope.ddmTasksListWindow.show( pn, appScope )
			.then( function( res ) {
				if( res.ok ) {
					appScope.ddmTasksListWindow.closeWindow();
					setTimeout( () => {
						appScope.init();
					}, 10 );
				}
			} )
		}
	}
	
	return Model;
} ] );