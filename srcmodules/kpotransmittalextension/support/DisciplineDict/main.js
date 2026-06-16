	
	let 	ProjectID
	let		ProjectName
	let  	dataUsers
	let 	DisciplineID
	let 	DisciplineName
	let		NewProject
	var 	urlPrefix = this.baseURL
    $(document).ready(function () {
			 
			
			//getting user list
				$.ajax( {
					type: "GET",
					url: urlPrefix,
					data: {
						"func"	:	"kpotransext.GetEDPMUsers"
					}
				} ).then( function( data ) {
						if( data.ok  ) {
							dataUsers = data.values
						} else {
							alert('GetEDPMUsers data.ok = false');
						}})

			//getting Discipline list

				$.ajax( {
						type: "GET",
						url: urlPrefix,
						data: {
							"func"	:	"kpotransext.GetDisciplines"
						}
				} ).then(function(data){
						if( data.ok  ) {
								//create AutoComplete UI component DISCIPLINE
							$("#discipline").kendoAutoComplete({
								dataSource: data.values,
								dataTextField: "Attr_Discipline",
								select: function (ev) {
					                var dataItem = this.dataItem(ev.item.index());
					                DisciplineName = dataItem.Attr_Discipline;
					                DisciplineID = dataItem.Attr_RecordID;
					            },
								change: function(e){
									var discipline = this.value(); 
									if (discipline == undefined || discipline == "" ){
										//$("#grid").hide();
										DisciplineID = undefined;
										updateDataGrid(ProjectID, DisciplineID);
									} else {
										if ((DisciplineID == undefined) || (DisciplineID == "")){
											alert("Please choose  Discipline from dictionaries");
										} else {
											if (ProjectID != undefined){
												updateDataGrid(ProjectID, DisciplineID);
											}
										}
									}
								}, //change: function
					            filter: "contains",
					            placeholder: "Select discipline..."
					        }); //$("#discipline").kendoAutoComplete
						} else {
							alert('GetDisciplines data.ok = false');
						}
					})
			
			//getting Projects and displaying field
				$.ajax( {
						type: "GET",
						url: urlPrefix,
						data: {
							"func"	:	"kpotransext.GetProjects",
						}
				} ).then( function( data ) {
						if( data.ok  ) {
							 //create AutoComplete UI component PROJECT		
					        $("#projects").kendoAutoComplete({
					            dataSource: data.values,
								autoWidth: true,
								size:	"large",
								dataTextField: "Attr_Description",
								select: function (ev) {
					                var dataItem = this.dataItem(ev.item.index());
					                ProjectName = dataItem.Attr_Description;
					                ProjectID = dataItem.Attr_RecordID;
					            },
								change: function(e){
											var value = this.value(); 
											if(value == undefined || value == "" ){
												ProjectID = undefined;
												updateDataGrid(ProjectID, DisciplineID);
											}else {
												if ((ProjectID == undefined) || (ProjectID == "")){
													alert("Please choose Project  from dictionary or Add new Project");
												} else {
													if (DisciplineID != undefined ){
														updateDataGrid(ProjectID, DisciplineID);
													}
												}
											}
								},
					            filter: "contains",
					            placeholder: "Select project..."
					        });
						} else {
							alert('ELSE');
						}
				} )

	
		
		//CREATE GRID
    	$("#grid").kendoGrid({
	                pageable: true,
	                toolbar: ["create"],
					columns: [
						{ field: "Attr_RecordID", hidden: true, title:"ID", name: "ID", editor: disabledField },
						{ field: "userName", title:"User Name", editor: userNameAutoCompleteEditor },
	                    { field: "userID", title:"userID", name: "User ID", editor: disabledField },
	                    { field: "userLogin", title:"User Login", editor: disabledField},
	                    { field: "MailAddress", title:"Mail Address", editor: disabledField},
	                    { command: ["destroy"], title: "&nbsp;", width: "200px" }
					],
	                editable: true,
					//columnMenu: true,
					save: function(e){
						var recordID = e.model.Attr_RecordID
						var selected = e.sender;
						SaveRowData(ProjectID, DisciplineID, recordID, UserLogin, UserName, UserID, UserMail);
					},
					remove: function(e){
						var recordID = e.model.Attr_RecordID
						var selected = e.sender;
						DeleteRowDataGrid(recordID);
					}
	    });

		function userNameAutoCompleteEditor(container, options) {
	        $('<input required data-bind="value:' + options.field + '"/>')
	            .appendTo(container)
	            .kendoAutoComplete({
	            dataSource: dataUsers,
	            dataTextField: "LastName",
	            filter: "contains",
	            minLength: 1,
	            select: function (ev) {
		                var dataItem = this.dataItem(ev.item.index());
		                UserID = dataItem.userID;
		                UserLogin = dataItem.userLogin;
		                UserMail = dataItem.MailAddress;
		                UserName = dataItem.LastName;
		            },
	        });
	    }
	    
	    function disabledField (container, options) {
	        $('<input required data-bind="value:' + options.field + '" disabled style="width:530px"/>')
	            .appendTo(container)
	    }
	    
	    function updateDataGrid (ProjectID, DisciplineID ){
			if (ProjectID == undefined || DisciplineID == undefined){
				dataSource = new kendo.data.DataSource({
		                pageSize: 20,
						data: []
		            });
	            var grid = $("#grid").data("kendoGrid");
				grid.setDataSource(dataSource);
				$("#grid").show();
			}else {
				$.ajax( {
						type: "POST",
						url: urlPrefix,
						data: {
							"func"	:	"kpotransext.GetGridData",
					   "ProjectID"	:	ProjectID,
					"DisciplineID"	:	DisciplineID
						}
				} ).then(function(data){
					dataSource = new kendo.data.DataSource({
		                pageSize: 20,
						data: data.values
		            });
					var grid = $("#grid").data("kendoGrid");
					grid.setDataSource(dataSource);
					$("#grid").show();
				})
			}
		}
		
		 function SaveRowData (ProjectID, DisciplineID, rowID, userLogin, userName, userID, MailAddress ){
			if (ProjectID == undefined || DisciplineID == undefined){
				alert("Please choose Project and Discipline from dictionaries");
				updateDataGrid(ProjectID, DisciplineID);
			}else {
					
				$.ajax( {
						type: "POST",
						url: urlPrefix,
						data: {
							"func"	:	"kpotransext.SaveUpdateRowDataGrid",
					   "ProjectID"	:	ProjectID,
					"DisciplineID"	:	DisciplineID,
							"rowID"	:	rowID,
					   "userLogin"	:	userLogin,
					   "userName"	:	userName,
					   "userID"		:	userID,
					   "MailAddress":	MailAddress
						}
				} ).then(function(data){
					if (data.ok == false){
						alert(data.errMSG)
					}
					updateDataGrid(ProjectID, DisciplineID);
				})
			}
		}
		
		function DeleteRowDataGrid (rowID){
			$.ajax( {
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"kpotransext.DeleteRowDataGrid",
						"rowID"	:	rowID
					}
			} ).then(function(data){
				if (data.ok == false){
					alert(data.errMSG)
				}
				updateDataGrid(ProjectID, DisciplineID);
			})
		}
		
		 $("#addPR").on("click", function() {
              //unbind open event of the AutoComplete
              NewProject = $("#projects").val()
              if (NewProject != '') {
              let result = confirm("The project name: '"+NewProject+"' will be added to Dictionary, are you sure?");
              	if (result){
					$.ajax( {
						type: "POST",
						url: urlPrefix,
						data: {
							"func"	:	"kpotransext.AddProject",
					  "NewProject"	:	NewProject
						}
					} ).then( function( data ) {
							if( data.ok  ) {
								alert('Project added successfully');
								location.reload(true);
							} else {
								alert(data.errMsg);
							}})
				}
              } else {
				alert('Project field is not filled in');
			  }
          });

	
	}); //document ready


