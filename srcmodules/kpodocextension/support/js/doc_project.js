var projectList=null;
function openCreateDocProjectDlg(objID)
{
	projectList={};
	var dlg=$("<div>");
	$("<span/>").text("Select project").appendTo(dlg);
	var sel=$("<select/>").attr("id","project_id").css({width:"100%"})
	//$("<input>").attr("id","project_id").appendTo(dlg);
	
	var p={
			func:'webform.securelookup',
			lookupName:'getProjects',
			P1:objID,
			PT1:"String"
		};
	$.ajax({  
		type: "GET",  
		url: baseURL ,   
		dataType: "text",
		data: p,
		success: function(res,textStatus){
			GenericLivelinkLookupResult(res,null,null,function(rs){
				if(rs.error){
					alert(decodeURIComponent(rs.errorDetail));
					return;
				}
				var len=rs.rows.length;				
				for(var i=0;i<len;i++){
					var r=rs.rows[i];
					projectList[r.CODE]=r
					var opt=$("<option>").attr("value",r.CODE).text(
							(r.CLOSED?'(Closed) ':'')+
							(r.CANCELED?'(Canceled) ':'')+
							(r.PROJECT_DOC&&!r.CLOSED&&!r.CANCELED?'(Opened) ':'')+							
							r.CODE+". "+r.NAME).appendTo(sel);					
				}
				sel.appendTo(dlg);
				
			});
			
		},
		error: function(e)
			{			
				console.log(e);
			}
		});
	dlg.dialog( {
	    buttons: { "Ok": function(){
	    	var pCode=$("#project_id").val()
	    	var isCanceled=projectList[pCode].CANCELED
	    	var isClosed=projectList[pCode].CLOSED
	    	if(isClosed){
	    		alert('This project is closed!')
	    		return;
	    	}
	    	if(isCanceled){
	    		if(!confirm('This project is canceled. Do you realy want to reopen it?'))
	    			return;
	    	}
	    	if(projectList[pCode].PROJECT_DOC&&!isCanceled&&!isClosed){
	    		if(!confirm("Project already created. Go to project document?"))
	    			return;
	    		else
	    			window.location="?func=ll&objID="+projectList[pCode].PROJECT_DOC+"&objAction=browse";
	    		return;
	    	}
	    	window.location="?func=ll&objId="+objID+"&objAction=ProjectActions&subAction=create_project_doc&project_code="+pCode
	    		+"&project_doc_id="+projectList[pCode].PROJECT_DOC
	    	$(this).dialog("close"); 	    	
	    	
	    } ,"Cancel": function(){
	    	$(this).dialog("close"); 	    	
	    	
	    } 
	
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:400,
	    resizable: false,
	    title: "Project creation",
	    modal: true
	  })
}


function openCloseProjectDlg(objID,objName){
	var dlg=$("<div>");
	
	$("<span/>").text("Enter revision letter: ").appendTo(dlg);
	var inp=$("<input/>").attr("id","revision_letter").attr("maxlength","1").css({width:"30px"}).val("X").change(
			function(){
		this.value=this.value.toUpperCase()
	});

	
	inp.appendTo(dlg); 
	dlg.dialog( {
	    buttons: { "Ok": function(){
	    	var revision_letter=$("#revision_letter").val();
	    	/*if(!revision_letter.trim()){
	    		alert("Please fill revision letter");
	    		return;
	    	}*/
	    	window.location="?func=ll&objId="+objID+"&revision_letter="+revision_letter+"&objAction=ProjectActions&subAction=close_project_doc"
	    	$(this).dialog("close"); 	    	
	    	
	    } ,"Cancel": function(){
	    	$(this).dialog("close");
	    	}
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:400,
	    resizable: false,
	    title: "Close project",
	    modal: true
	  })
}

function openCancelProjectDlg(objID,objName){
	var dlg=$("<div>");
	$("<span/>").html("Do you really want to cancel project document <b>'"+objName+"'</b>?").appendTo(dlg);
	
	dlg.dialog( {
	    buttons: { "Ok": function(){
	    	window.location="?func=ll&objId="+objID+"&objAction=ProjectActions&subAction=cancel_project_doc&nextURL="+encodeURIComponent(location.href);
	    	$(this).dialog("close"); 	    	
	    	
	    } ,"Cancel": function(){
	    	$(this).dialog("close");
	    	}
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:400,
	    resizable: false,
	    title: "Cancel project",
	    modal: true
	  })
}
function openReopenCanceledProjectDlg(objID,objName){
	var dlg=$("<div>");
	$("<span/>").html("Do you really want to reopen project document <b>'"+objName+"'</b>?").appendTo(dlg);
	
	dlg.dialog( {
	    buttons: { "Ok": function(){
	    	window.location="?func=ll&objId="+objID+"&objAction=ProjectActions&subAction=reopen_project_doc&nextURL="+encodeURIComponent(location.href);
	    	$(this).dialog("close"); 	    	
	    	
	    } ,"Cancel": function(){
	    	$(this).dialog("close");
	    	}
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:400,
	    resizable: false,
	    title: "Reopen cancelled project",
	    modal: true
	  })
}
function openConnectWithMasterDlg(objID,DocName,asBuiltFolderID){
	var dlg=$("<div>");
	var frm=$('<form name="ConnectWithMasterFrm"/>');
	var now = new Date();
	var tbl=$('<table border="0" width="100%"></table>');
	var tr
	tr=$("<tr/>")
	$("<td/>").text("Select desired master").css({"font-weight":"bold",width:100}).appendTo(tr);
	$("<td/>").append(
			$('<input type="hidden"/>').attr("id","masterDoc_ID").attr("name","masterDoc_ID").css({width:"100%"})
		).append(
			$('<input type="hidden"/>').attr("id","masterDoc_PathSaved").attr("name","masterDoc_PathSaved").css({width:"100%"})
		).append(
			$('<input type="text"/>').attr("id","masterDoc_Path").attr("name","masterDoc_Path")
			.css({width:"68%"})			
		)/*.append(
			$('<input type="button"/>').val("Select").css({width:"29%"}).click(function(){
				window.open(baseURL +"?func=ll&objAction=targetBrowse&&objID="+asBuiltFolderID+"&"+
							"headerLabel=Select%20Master%20document&selectScreen={136}&formname=ConnectWithMasterFrm&itemID="+objID+ "&fieldprefix=masterDoc",
							"selectMasterDlg",
							"width=600,height=360,resizable=yes,menubar=no,scrollbars=yes,toolbar=no") 
			})
		)*/
		.appendTo(tr);
	
	tr.appendTo(tbl);
	tbl.appendTo(frm);
	frm.appendTo(dlg);
	dlg.dialog( {
	    buttons: { "Ok": function(){
	    				
			if ( !$("#masterDoc_ID").val() )
			{
				alert('You mast select master document!');
			}
			else
			{
				$.ajax({  
					type: "GET",  
					url: baseURL ,   
					dataType: "json",
					data: { 
						func: "ncocdocex.ProjectActions", 
						projectDocId: objID, 
						masterDocId: $("#masterDoc_ID").val(),
						action:'connect_with_master'
					},
					success: function(res, textStatus){	
						if(!res.ok){
							alert("Could not connect document with selected master. Error: "+res.errMsg);
						}else{
							alert("Project document is successfully connected with master.");
							window.location.reload();
						}
							
					},
					error: function(e)
					{			
						alert( 'Some unexpected error has occurs during connection with master!' );
					}
				});			       	
			}	
	    	
	    } ,"Cancel": function(){
	    	
			$(this).dialog("close"); 	    	
	    	
	    } 
	
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:500,
	    resizable: false,
	    title: "Connection with master",
	    modal: true
	  })
	  $("#masterDoc_Path")
	  	.blur(function(){
			var oldValue=$("#masterDoc_PathSaved").val();//$(this).attr('oldValue')
			if(oldValue)
				this.value=this.value==''?'':oldValue;
			else
				this.value='';
		})
	  .autocomplete({
			minLength: 1,
			source: function(req,resp){			
				var p;				
				p={
					func:'webform.securelookup',
					lookupName: 'getMasterDocuments',
					P1:req.term,
					PT1:'string',
					P2:req.term,
					PT2:'string'
				};
			
				$.ajax({
					type: 'get',  
					url: baseURL,   
					dataType: 'text',
					data: p,
					success: function(res,textStatus){
						GenericLivelinkLookupResult(res,null,null,function(rs){
							if(rs.error){
								alert(decodeURIComponent(rs.errorDetail));
								return;
							}
							var data=rs.rows;
							resp(data);
						});
					},
					error: function(e){alert(e);}
				});
				
			},
			select: function( event, ui ) {
				if(ui.item){
					$("#masterDoc_ID").val(ui.item.DATAID);
					$("#masterDoc_Path").val(ui.item.DOCPATH);//.attr("oldValue",ui.item.DOCNUMBER)
					$("#masterDoc_PathSaved").val(ui.item.DOCPATH);
					/*this.value=ui.item.DATAID;
					this.oldValue=ui.item.DATAID;*/
				}
				return false;
			}
			}
			
		).data( 'autocomplete' )._renderItem = function( ul, item ) {
			return $('<li></li>')
				.data( 'item.autocomplete', item )
				.append('<a><b>' + item.DOCNUMBER + '</b><br/>' + item.DOCPATH + '</a>')
				.appendTo(ul);
		}
		
}
function openCreateRevisionDlg(objID, currentRevision){
	var dlg = $("<div>");
	var now = new Date();
	var tbl = $('<table border="0"></table>');
	var tr = $("<tr/>");
	$("<td/>").text("Current revision: ").css("font-weight","bold").appendTo(tr);
	$("<td/>").text(currentRevision).appendTo(tr);
	tr.appendTo(tbl);
	var newRevision = currentRevision;
	if(currentRevision == '-01')
		newRevision = 'A01';
	else if(currentRevision && currentRevision.length >= 2){
		if(isNaN(currentRevision)){
			var xx = currentRevision.substr(1);
			xx = new Number(xx) + 1;
			xx = xx + "";
			newRevision = currentRevision[0] + xx;
		} else {
			var nn = currentRevision;
			nn = new Number(nn) + 1;
			nn = nn + "";
			if(nn.length < 2){
				nn = "0" + nn;
			}
			newRevision = nn;
		}
	}
	
	tr = $("<tr/>");
	$("<td/>").text("New revision: ").css("font-weight","bold").appendTo(tr);
	$("<td/>").append(
			$("<input/>").attr("id","new_revision_code").attr("maxlength","3").attr("size","3").css({width:"100%"}).val(newRevision)
		).appendTo(tr);
	tr.appendTo(tbl);
	
	tr = $("<tr/>");
	$("<td/>").text("Revision Date: ").css("font-weight","bold").appendTo(tr);
	$("<td/>").append(
			$("<input/>").attr("id","new_revision_date")/*.attr("type","date").attr("format","d-M-yy")*/.css({width:"100%"}).val(now)
		).appendTo(tr);
	tr.appendTo(tbl);
	/*
	tr = $("<tr/>");
	$("<td/>").attr("colspan","2").append(
			$("<span/>").text("Note: You should add files after revision creation!").css({color:"red"}).val(now)
		).appendTo(tr);
	tr.appendTo(tbl); */
	
	tbl.appendTo(dlg);
	dlg.dialog({
		buttons: { 
			"Ok": function(){
				console.log('qw = ', $("#new_revision_code").val().length);
				if ($("#new_revision_code").val().length < 2) {
					alert('Revision code should contain more than 1 symbol');
				} else {
					$.ajax({
						type: "GET", 
						url: baseURL, 
						dataType: "text", 
						data: {
							func: "kpodocex.CreateRevision", 
							obj_Id: objID, 
							REVISION_CODE: $("#new_revision_code").val().toUpperCase(),
							REVISION_DATE: $("#new_revision_date").val(),
							nextUrl : encodeURIComponent(window.location.href)
						}, 
						success: function(res, textStatus){
							
							pp3 = res.substring(0, 5);
							pp3 = res.substring(0, 5);
							
							len = res.length;
							pp4 = res.substring(6, len);
							
							if (pp3 == "error")
							{
								alert( pp4 );
							}
							else
							{
								window.location = window.location.href;
							}
						}, 
						error: function(e){
							alert('Some unexpected error during creating revision!');
						}
					});
				}
			}, "Cancel": function(){
				$(this).dialog("close");
			}
		},
		close: function (event, ui) {
			$(this).remove(); 
		},
		width:400,
		resizable: false,
		title: "Create revision",
		modal: true
	})
	$("#new_revision_date").datepicker(); 
	$("#new_revision_date").datepicker("option", "dateFormat", "dd-M-yy" );
	$("#new_revision_date").datepicker().datepicker("setDate", new Date());
}

function showCriticality(nodeID){
	var html = "<div id='dialog'><img src='/img/ncoctransmittalextensions/loading_circle-sm.gif'></div>'"
	var dlg=$(html);
	dlg.dialog( {
	    buttons: { "OK": function(){
							$(this).dialog("close");
						 } 
	    },
	    close: function (event, ui) {
	    	$(this).remove(); 
	    },
	    width:650,
	    resizable: false,
	    title: "Criticality Details",
	    modal: true
	});
	$.ajax({
		url: baseURL + "?func=ncocdocex.getCriticalityData",
		data: {
			nodeID: nodeID, 
			_t:(new Date().getTime()+'')
		},
		type:"GET",
		dataType:"json",
		success:function(res) { 
			if (res != undefined && res.OK) {
				var table = "<table border='0'>" +
								"<tr>" + 
									"<td width='150'><b>Business Process:</b></td>" + 
									"<td width='500'>" + res.criticalityData.businessProcess + "</td>" + 
								"</tr>" + 
								"<tr>" + 
									"<td width='150'><b>Originator:</b></td>" + 
									"<td width='500'>" + res.criticalityData.originator + "</td>" + 
								"</tr>" + 
								"<tr>" + 
									"<td width='150'><b>Criticality:</b></td>" + 
									"<td width='500'>" + res.criticalityData.criticality + " (" + res.criticalityData.criticalityDescription + ")&nbsp&nbsp<div style='float:right'><a href='" + res.criticalityData.categoryUrl + "'>Edit</a></div></td>" + 
								"</tr>" + 
								"<tr>" + 
									"<td width='150'><b>Re-Validation Date:</b></td>" + 
									"<td width='500'>" + res.criticalityData.reValidationDate + "</td>" + 
								"</tr>" + 
								"<tr>" + 
									"<td width='150'><b>Last Review:</b></td>" + 
									"<td width='500'>" + res.criticalityData.lastReview + "</td>" + 
								"</tr>" + 
								"<tr>" + 
									"<td width='150'><b>Notification Group:</b></td>" + 
									"<td width='500'>" + res.criticalityData.notificationGroup + "</td>" + 
								"</tr>" + 
								"<tr>" + (res.criticalityData.documentOriginator == undefined ? "" :
									"<td width='150'>&nbsp&nbsp&nbspDocument Originator:</td>" + 
									"<td width='500'>" + res.criticalityData.documentOriginator + "</td>" + 
								"</tr>") + 
								"<tr>" + (res.criticalityData.focalPoint == undefined ? "" :
									"<td width='150'>&nbsp&nbsp&nbspFocal point:</td>" + 
									"<td width='500'>" + res.criticalityData.focalPoint + "</td>" + 
								"</tr>") + 
								"<tr>" + (res.criticalityData.processOwner == undefined ? "" :
									"<td width='150'>&nbsp&nbsp&nbspProcess owner:</td>" + 
									"<td width='500'>" + res.criticalityData.processOwner + "</td>" + 
								"</tr>") +
								"<tr>" + 
									"<td width='150'>&nbsp</td>" + 
									"<td width='500'>&nbsp</td>" + 
								"</tr>" +
								"<tr>" + 
									"<td width='150'><b>Sent Notifications:</b></td>" + 
									"<td width='500'>&nbsp</td>" + 
								"</tr>" +
						   "</table>";
						   
				var tableNotif = "<div style='height: 120px; overflow: auto;'><table border='0'>" + 
										"<tr>" +
											"<td width='170'><b>Sent Date<b></td>" + 
											"<td width='60'><b>Revision</b></td>" + 
											"<td width='140'><b>Document Originator</b></td>" +
											"<td width='140'><b>Focal Point</b></td>" +
											"<td width=140'><b>Process Owner</b></td>" +
											
									    "</tr>";
					for (var i = 0; i < res.criticalityData.sendInfo.length; i++) {
						tableNotif += "<tr>" + 
											"<td width='170'>" + (res.criticalityData.sendInfo[i].SENT_DATE == null ? "-" : res.criticalityData.sendInfo[i].SENT_DATE) + "</td>" + 
											"<td width='60'>" + (res.criticalityData.sendInfo[i].REVISION == null ? "-" : res.criticalityData.sendInfo[i].REVISION) + "</td>" + 
											"<td width='140'>" + (res.criticalityData.sendInfo[i].DOCUMENT_ORIGINATOR == null ? "-" : res.criticalityData.sendInfo[i].DOCUMENT_ORIGINATOR) + "</td>" +
											"<td width='140'>" + (res.criticalityData.sendInfo[i].FOCAL_POINT == null ? "-" : res.criticalityData.sendInfo[i].FOCAL_POINT) + "</td>" +
											"<td width='140'>" + (res.criticalityData.sendInfo[i].PROCESS_OWNER == null ? "-" : res.criticalityData.sendInfo[i].PROCESS_OWNER) + "</td>" +
									  "</tr>"
					}
				tableNotif += "</table></div>";
				$("#dialog").html(table + tableNotif);
			}
			else {
				if (res) {
					console.log(res.errMsg);
					$("#dialog").html(res.errMsg);
				}
				else {
					console.log("Unexpected server error");
					$("#dialog").html("Unexpected server error");
				}
			}
		},
		error:function(res) {
			console.log("Bad thing happened! " + res.statusText);
			$("#dialog").html(res.statusText);
		}
	});
	
}


function openSupersedDlg(objID, currentDocName){
	var dlg = $("<div>");
	var tbl = $('<table border="0"></table>');
	var tr = $("<tr/>");
	$("<td/>").text("Current document: ").css("font-weight","bold").appendTo(tr);
	$("<td/>").text(currentDocName).appendTo(tr);
	tr.appendTo(tbl);
	tr = $("<tr/>");
	$("<td/>").text("Superseded by: ").css("font-weight","bold").appendTo(tr);
	$("<td/>").append(
			$("<input/>").attr("id","supersed_document_name").css({width:"100%"})
		).appendTo(tr);
	tr.appendTo(tbl);
	
	tbl.appendTo(dlg);
	dlg.dialog({
		buttons: { 
			"Ok": function(){
				if ($("#supersed_document_name").val() == undefined || $("#supersed_document_name").val().length < 1) {
					alert('Please fill superseding document name');
				} else {
					$.ajax({
						type: "GET", 
						url: baseURL, 
						dataType: "json", 
						data: {
							func: "kpodocex.supersedDocument", 
							objId: objID, 
							currentDocName: currentDocName,
							supersedingDocName: $("#supersed_document_name").val(),
							nextUrl : encodeURIComponent(window.location.href)
						}, 
						success: function(res, textStatus){
							
							if (!res.ok)
								alert(res.errMsg)
							else
							{
								window.location = window.location.href;
							}
						}, 
						error: function(e){
							alert('Some unexpected error during superseding document!');
						}
					});
				}
			}, "Cancel": function(){
				$(this).dialog("close");
			}
		},
		close: function (event, ui) {
			$(this).remove(); 
		},
		width:400,
		resizable: false,
		title: "Supersed document",
		modal: true
	})
}


