let res;
function checkPackage(packageId){
	$("#action").val("checkPackage");
	$("#packageId").val(packageId);
	$("#nextUrl").val(currentUrl)
	document.forms.PackagesForm.submit();
}
function processPackage(packageId, documentCount, setCount, isRejectPackage){
	if(isRejectPackage){
		var msg='Reject package (package will be moved to Reject folder)?'
		if($( "#sourceType" ).val()=='local')
			msg='Reject package (package will be deleted)?'
		if(!confirm(msg))
			return;
		$("#action").val("rejectPackage");
	}
	else{
		if(!confirm('Process this package?'))
			return;
		$("#action").val("processPackage");
	}
	$("#packageId").val(packageId);
	$("#documentCount").val(documentCount);
	$("#setCount").val(setCount);
	document.forms.PackagesForm.submit();
}
function reserveDocNumbers()
{
	document.forms.PackagesForm.method='post'
	$("#action").val("reserveDocument");
	document.forms.PackagesForm.submit();
}
function onShowOnlyErrors(isHideOkRows){
	var rows=$(".result_ok").parent().parent();
	if(isHideOkRows)
		rows.hide();
	else
		rows.show();
}

function updateRows(action){
	
//get attr for displayed
	$.ajax({
				type: 	"POST", 
				 url:	"http://kpcapp81.kio.kz/otcs/cs.exe", 
				data: 	{
						"func"	:	"kpodocex.getAttrForAction",
						"action": action
						},
			 success: 	function(response){ 
					res = response;
						Headerreset(res, false);
						gridPanelReset (res, alldata.PageData.regResult.processStatus,  false);
					}	
		});
}

function gridPanelReset(response, data,  startPage){
	
		const gridPanel = document.querySelector("#gridPanel");
		gridPanel.innerHTML = ''
		let index = 0
		let elem
		let starthtml
		data.forEach(function(tds){
			index ++
			let tr = document.createElement('tr');
			
			if (tds.id){
				tr.id = 'r'+tds.id
			}
			
			tr.innerHTML += `<td align="right"> ${index} </td>`
				
			if ((tds.errors === null) || tds.errors ==0){
				tr.innerHTML +=  `<td><span style="color: green" class="result_ok">OK</span></td>`
			}else {
				tr.innerHTML +=  `<td><span style="color: red" class="result_error">${tds.errmsg}</span></td>`
			}
			
			response.forEach(function(item){
				if (startPage){
					if ((item == 'Document Number')&&(tds.level == 1)){
						
						tr.innerHTML += `<td colspan="2">${tds[item]}</td>`
							
					}else if ((item == 'Document Number')&&(tds.level == 2)) {
						
						tr.innerHTML += `<td style width="15px"> </td><td>${tds[item]}</td>`
							
					}else {
						
						tr.innerHTML += createTD(tds[item])
					}
					
				}else{
					if ((item.displayname == 'Document Number')&&(tds.level == 1)){
						
						tr.innerHTML += `<td colspan="2">${tds[item.displayname]}</td>`
							
					}else if ((item.displayname == 'Document Number')&&(tds.level == 2)) {
						
						tr.innerHTML += `<td style width="15px"> </td><td>${tds[item.displayname]}</td>`
							
					}else {
						
						tr.innerHTML += createTD(tds[item.displayname])
					}
					
				}
			});
			if (tds.level == 2){
				let idparent = tds.idbook
				const trParent = document.querySelector("#r"+tds.idbook);
				trParent.after(tr);
			}else{
				gridPanel.appendChild(tr);
			}
			
		})

}

function Headerreset(response, startPage){
	
		const headerdetail = document.querySelector("#headerdetail");
		headerdetail.innerHTML = `<th>#</th><th>Status</th>`
		let index
		let elem
		response.forEach(function(item){
			if (startPage){
				 elem = createTH(item)
			}else {
				 elem = createTH(item.displayname)
			}
			//console.log(elem);
			headerdetail.innerHTML += elem
		})
}

function createTH (el){
	if (el === 'Document Number'){
		return `<th colspan="2">${el}</th>`
	}else {
		return `<th>${el}</th>`
	}
		
	
}

function createTD (el){
	if (el == null)
	{
		return `<td>  </td>`
	}else{
		return `<td>${el}</td>`
	}
}






