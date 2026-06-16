function AJAXSubmit(urlPrefix){
	const form = document.getElementById("theForm");
	$.ajax	( {
		
		type: "POST",
		url: urlPrefix,
		data: new FormData(form),
		processData: false,
		contentType: false,
		success: function(response, status, xhr){ 
			var ct = xhr.getResponseHeader("content-type") || "";
			if (ct.indexOf('html') > -1) {
				alert("Error dispatching request. You maybe need to log in...");
			}
			if (ct.indexOf('json') > -1) {
				if(response.ok){
					var jsonString = JSON.stringify(response.value);				
					document.getElementById("JsonArea").value = jsonString;
					prettyPrint();
					//alert("Success!")
				} else {
					alert(response.errMsg)
				}
			}
		},
		error: function (jqXHR, exception) {
			var msg = '';
			if (jqXHR.status === 0) {
				msg = 'Not connect.\n Verify Network.';
			} else if (jqXHR.status == 404) {
				msg = 'Requested page not found. [404]';
			} else if (jqXHR.status == 500) {
				msg = 'Internal Server Error [500].';
			} else if (exception === 'parsererror') {
				msg = 'Requested JSON parse failed.';
			} else if (exception === 'timeout') {
				msg = 'Time out error.';
			} else if (exception === 'abort') {
				msg = 'Ajax request aborted.';
			} else {
				msg = 'Uncaught Error.\n' + jqXHR.responseText;
			}
			
			alert(msg);
		}
	} )}; 

	function formatJSONWithLineBreaks(jsonString) {
		    try {
		       
		        const jsonObject = JSON.parse(jsonString);
		        
		        
		        return formatJSONWithCustomStringifier(jsonObject, 0);
		    } catch (error) {
		        throw new Error(`Invalid JSON: ${error.message}`);
		    }
		};

		function formatJSONWithCustomStringifier(data, depth = 0, indent = '  ') {
		    const currentIndent = indent.repeat(depth);
		    
		    if (Array.isArray(data)) {
		        if (data.length === 0) return '[]';
		        
		       
		        const shouldBreak = data.some(item => 
		            typeof item === 'object' && item !== null || 
		            Array.isArray(item) ||
		            (typeof item === 'string' && item.includes('\n'))
		        ) || data.length > 3;
		        
		        if (shouldBreak) {
		            const items = data.map(item => 
		                indent.repeat(depth + 1) + formatJSONWithCustomStringifier(item, depth + 1, indent)
		            ).join(',\n');
		            return `[\n${items}\n${currentIndent}]`;
		        } else {
		            const items = data.map(item => 
		                formatJSONWithCustomStringifier(item, 0, indent)
		            ).join(', ');
		            return `[${items}]`;
		        }
		    }
		    
		    if (typeof data === 'object' && data !== null) {
		        const keys = Object.keys(data);
		        if (keys.length === 0) return '{}';
		        
		        const items = keys.map(key => {
		            const value = formatJSONWithCustomStringifier(data[key], depth + 1, indent);
		            return `${indent.repeat(depth + 1)}"${key}": ${value}`;
		        }).join(',\n');
		        
		        return `{\n${items}\n${currentIndent}}`;
		    }
		    
		    if (typeof data === 'string') {
		        
		        return JSON.stringify(data);
		    }
		    
		   
		    return JSON.stringify(data);
		};
	
	function formatTextareaJSON(textarea, validate = true) {
		    const input = textarea.value;
		    
		    if (!input.trim()) {
		        return; 
		    }
		    
		    try {
		       
		        const formatted = formatJSONWithLineBreaks(input);
		        
		       
		        const start = textarea.selectionStart;
		        const end = textarea.selectionEnd;
		        
		       
		        textarea.value = formatted;
		        
		       
		        textarea.setSelectionRange(0, 0);
		        
		        textarea.scrollTop = 0;
		        
		    } catch (error) {
		        if (validate) {
		           
		            alert(`Invalid JSON:\n${error.message}`);
		            
		            
		            if (error.message.includes('position')) {
		                const match = error.message.match(/position (\d+)/);
		                if (match) {
		                    const position = parseInt(match[1], 10);
		                    textarea.focus();
		                    textarea.setSelectionRange(position, position + 1);
		                }
		            }
		        }
		       
		        textarea.value = input;
		    }
};
	function prettyPrint(){
			const textarea = document.getElementById('JsonArea');
			formatTextareaJSON(textarea);
	};