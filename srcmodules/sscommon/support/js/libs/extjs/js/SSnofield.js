Ext.define('SSNofield', {
    extend:'Ext.form.FieldContainer',
	xtype: 'ssnofield',
	record:{},
    mixins:{  
        field:'Ext.form.field.Field'
    },
   	
    initComponent: function(){
        var me = this
		me.setHTML(me.value)
		me.value = undefined
		me.valueId = undefined
		me.callParent();
		//console.log('ssofield',me);
    },
	getValue: function(){
		var me = this
		var retval
		if (me.valueId) {
			
			retval = me.valueId
		}else{
		
			retval = me.value
		}
		/*
		try {
						
			var sdi = me.store.data.items
			var rec
			var ff=-1;
		
			for(var i=0;i< sdi.length;i++){
				if (sdi[i].data.name == value){
					value = sdi[i]
					ff=i
					break;
				}
			}

			if (ff>-1){
				rec = sdi[ff]
				retval = rec.data.name
				
			}
		}catch(err1){
			retval = value
		}
		
*/
		return retval
	},
	setHTML:function(val){
	
		var me = this
		me.html ='';
		
		function tryStore(value){
			var retval = ''
			if (value){
			
				try{

					retval = me.store.getById(value).raw.name
					
				}catch(err){
					
					retval = value
				}
			}
			
			return retval	
		}
		
		if(me.record.type == 'customattr'){
	
	
		
			var str = ""
			var comma = ""
			var i,j,fileds
			var value = []
		
			value = val
		
			
			for (i in value){ // по multivalue-ям
				if (!value.propertyIsEnumerable(i)) continue;
				try{
					fields = eval( '(' + decodeURIComponent( value[i] ) + ')')
					
					str += comma+'<p>Нарушение:<b> ' + ((fields[0].value)?fields[0].value:'') + '</b></p>';
					str += '<p> Уточнение:<b> ' + ((fields[1].value)?fields[1].value:'') + '</b></p>';
					str += '<p> Уточнение для Описания:<b> ' + ((fields[2].value)?fields[2].value:'') + '</b></p>';
					str += '<p> Дата протокола:<b> ' + ((fields[3].value)?fields[3].value:'') + '</b></p>';
					str += '<p> Номер протокола:<b> ' + ((fields[4].value)?fields[4].value:'') + '</b></p>';
					comma  = '<br>'
				}catch(err){
				
				}
			}
			
			me.html = str
		}else
		
		
		
		
		
		
		if (me.record.type == 'textarea' ){
			
			//me.html = '<div style=" overflow: auto; width: 100%; height: 100px; " title="'+me.html+'">'+me.html.replace(/\n/g, "</br>")+'</div>'
			
			me.html = tryStore(val).replace(/\n/g, "</br>")
			
		} else
		if ( Ext.isArray(val) ){
		
			
			
			me.html = tryStore(val[0])
			
			for (var i=1;i<val.length;i++){
				me.html += '&nbsp;<br/>'+tryStore(val[i])
			}

		}else{
		
			me.html = tryStore(val)
		}
		
		
		
	}
});




























