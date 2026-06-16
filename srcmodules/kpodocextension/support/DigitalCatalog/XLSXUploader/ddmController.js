app.factory('DdmController', ['$http', function() {
	function Model( data ) {
		if ( data ) {
			this.setData( data );
		}
	};
	Model.prototype = {
		
		setData : function( data ) {
			angular.extend( this, data );
		},
		getPosition : function ( element ) {
			var xPosition = 0;
			var yPosition = 0;
			var initialElement = element;
			
			while ( element && element != document.body/*!element.classList.contains( "modal-dialog" )*/ ) {
				xPosition += element.offsetLeft - element.scrollLeft + element.clientLeft;
				yPosition += element.offsetTop - element.scrollTop + element.clientTop;
				element = element.offsetParent;
			}
			element = initialElement
			while ( element && element != document.body/*!element.classList.contains( "modal-dialog" )*/ ) {
				yPosition -= element.scrollTop;
				element = element.parentElement;
				if( element.classList.contains( 'windowTemplate_block' ) ) {
					break
				}
			}
			
			if( yPosition + 300 > window.innerHeight ) {
				yPosition = yPosition - 300 - 35;
			}
			return { x: xPosition, y: yPosition };
		},
		
		delUserOfDiscipline : function( ddmid, disciplineID, userID ) {
			
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.delUserOfDiscipline",
					"ddmid"	:  ddmid,
					"disciplineID" : disciplineID,
					"userID" : userID
				}
			} ) )
			.then( function( res ){
				
					return Promise.resolve( res );
			} );
		},
		
		saveDisciplinesData : function( ddmid, disciplinesData ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.saveDisciplinesData",
					"ddmid"	:  ddmid,
					"disciplinesData" : JSON.stringify( disciplinesData )
				}
			} ) )
			.then( function( res ){
				
					return Promise.resolve( res );
			} );
		},
		getUGDisciplines : function( query, type ) {
			
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getUGDisciplines",
					"type"	:  type,
					"query" :	( query ) ? query : ''
				}
			}) )
			.then( function( res ){
				
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg )
				}
			} );
		},
		getUG : function( query, type ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getUG",
					"type"	:  type,
					"query" : 	query
				}
			}) )
			.then( function( res ){
				
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg )
				}
			} );
		},
		deleteDDMDocument : function( documentID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"			:	"ddcatalog.deleteDDMDocument",
					"documentID"	:	documentID
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		getTasksList : function( ddmID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getUserTasksForDDM",
					"ddmID"	:	ddmID
				}
			} ) )
			.then( function( res ) {
				
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg );
				}
			} )
		},
		
		getDisciplinesList : function( ddmID ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDDMDisciplinesList"
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					
					return Promise.resolve( res.data );
				} else {
					
					throw new Error( res.errMsg );
				}
			} )
		},
		
		deleteDDM : function( ddmID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.deleteDDM",
					"ddmID"	:	ddmID
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		getSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getXLSXUploaderSettings"
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		getDDMList : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDDMListData"
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		getDDMDocumentsForTask : function( workID, subWorkID, taskID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDDMDocumentsDataForTask",
					"workID"	:	workID,
					"subWorkID"	:	subWorkID,
					"taskID"	:	taskID
				}
			} ) )
			.then( function( res ) {
				
				return Promise.resolve( res );
			} )
		},
		
		getTaskDisciplinesData : function( workID, subWorkID, taskID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getTaskDisciplinesData",
					"workID"	:	workID,
					"subWorkID"	:	subWorkID,
					"taskID"	:	taskID
				}
			} ) )
			.then( function( res ) {
				
				return Promise.resolve( res );
			} )
		},
		
		getDDMDocuments : function( ddmID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getDDMDocumentsData",
					"ddmID"	:	ddmID
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		createNewDDMDocument : function( ddmID, projectName, tableName, refTableName, dataForSave ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.createNewDDMDocument",
					"ddmID"	:	ddmID,
					"projectName":	projectName,
					"tableName":	tableName,
					"refTableName":	refTableName,
					"document"	: JSON.stringify( dataForSave )
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		},
		
		updateDDMDocumentsData : function( ddmID, dataForSave ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.updateDDMDocumentsData",
					"ddmID"	:	ddmID,
					"documents"	: JSON.stringify( dataForSave )
				}
			} ) )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
		}
	}
	return Model;
} ] );