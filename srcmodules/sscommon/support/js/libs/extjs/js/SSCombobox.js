/*
*		We need this anyMatch: true,
*		to filter settings
*/

Ext.define('SSCombobox', {
	extend:'Ext.form.field.ComboBox',
	xtype: 'sscombobox',	
	anyMatch:false,
	wasValid:false,
	fieldSubTpl: [
        '<div class="{hiddenDataCls}" role="presentation"></div>',
        '<input id="{id}" type="{type}" {inputAttrTpl} class="{fieldCls} {typeCls} {editableCls}" autocomplete="off"',
            '<tpl if="value"> value="{[Ext.util.Format.htmlEncode(values.value)]}"</tpl>',
            '<tpl if="name"> name="{name}"</tpl>',
            '<tpl if="placeholder"> placeholder="{placeholder}"</tpl>',
            '<tpl if="size"> size="{size}"</tpl>',
            '<tpl if="maxLength !== undefined"> maxlength="{maxLength}"</tpl>',
            '<tpl if="readOnly"> readonly="readonly"</tpl>',
            '<tpl if="disabled"> disabled="disabled"</tpl>',
            '<tpl if="tabIdx"> tabIndex="{tabIdx}"</tpl>',
            '<tpl if="fieldStyle"> style="{fieldStyle}"</tpl>',
			// это дл€ раскрыти€ комбобокса по клику поле
			'onclick=" var cbx = Ext.getCmp( \'{id}\'.substr(0,\'{id}\'.lastIndexOf(\'-\') ));', 
			'if (cbx){ if (!cbx.isExpanded){ cbx.expand() }else{ cbx.collapse()}} "',
            '/>',
        {
            compiled: true,
            disableFormats: true
        }
    ],
	//ignoreMonitorTab:true,
	initComponent: function() {
		var me = this;
		
		if (!me.disabled && !me.noCross){
			Ext.apply(me,{
				trigger2Cls:'x-form-trigger',
				trigger1Cls:'x-form-clear-trigger',
				onTrigger1Click:function(){
				
					this.clearValue();
				}
			})
		}
		
		
		me.callParent();
		
		me.on('change',function(b1,newVal){
			var me=this
			
			//var rec = me.findRec( me.getValue() )
			var rec = me.findRec( newVal )
			//console.log('newVal',newVal,rec)
			if (rec) {

				rec = rec.data
				me.valueId = rec.id
				
				//me.value = rec.name
				me.wasValid = true
				me.store.clearFilter(true);
				//console.log('YS',me.getValue())
				
			}else{
				me.valueId = undefined
				me.wasValid = false
				//console.log('NO',me.getValue())
			}
			me.isValid()
		
		})

		me.on('focus',function(){
			
			me.clearInvalid()//чтобы не сбивалс€ курсор при вводе из-за проверок	
			me.store.clearFilter(true);
			//me.expand();
		})
		
		me.on('specialkey', function(field, e){
			//устран€ет глюк в Chrome с перескакивающим фокусом при табул€ции
			me.ignoreMonitorTab = false
		})
		me.on('click',function(){
			alert('click  aaaoaoodfo')
			//me.clearInvalid()//чтобы не сбивалс€ курсор при вводе из-за проверок	
			//me.store.clearFilter(true);
		})
	},
	
	findRec: function(value){
		var me = this
		rec = me.findRecordByValue(value)
		if (!rec){
		
					var sdi = me.getStore().data.items
				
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
							//console.log('recmy',rec)
							//me.valueId[me.valueId.length] = valueId.data.id;
							//array[array.length] = valueId.data.name;
							
						}
		}else{
		//console.log('recst',rec)
		}
		
		return rec
	},
	
	doQuery: function(queryString, forceAll, rawQuery) {
		
		//if (!this.anyMatch){
		//	return this.callParent(arguments);
		//};
		queryString = queryString || '';
		
		var me = this,
			qe = {
				query: queryString,
				forceAll: forceAll,
				combo: me,
				cancel: false
			},
			store = me.store,
			isLocalMode = me.queryMode === 'local',
			needsRefresh;

		if (me.fireEvent('beforequery', qe) === false || qe.cancel) {
			return false;
		}

	
		queryString = qe.query;
		forceAll = qe.forceAll;

		
		if (forceAll || (queryString.length >= me.minChars)) {
			
			me.expand();
			//console.log('expanded')
	
			if (!me.queryCaching || me.lastQuery !== queryString) {
				me.lastQuery = queryString;

				if (isLocalMode) {
					
					//store.suspendEvents();
					
				/*
					var b
					if(me.activeFilter){
						if(me.store.filters.getCount()>1){
							me.store.filters.remove(me.activeFilter);
							b=me.store.filters.getRange()
						}
						me.store.clearFilter(true);
						if(b){
							me.store.filter(b)
							
						}
					}
					*/
					//needsRefresh = me.clearFilter();
					
					if (queryString || !forceAll) {
						me.activeFilter = new Ext.util.Filter({
							root: 'data',
							anyMatch: me.anyMatch,
							property: me.displayField,
							value: queryString
						});
						
						store.filters.clear();		
						
						store.filter(me.activeFilter);
						
						needsRefresh = true;
					} else {
						delete me.activeFilter;
					}
					store.resumeEvents();
					if (me.rendered && needsRefresh) {
						me.getPicker().refresh();
					}
				} else {
					
					me.rawQuery = rawQuery;

					
					
					if (me.pageSize) {
						
						me.loadPage(1);
					} else {
						store.load({
							params: me.getParams(queryString)
						});
					}
				}
			}

			
			if (me.getRawValue() !== me.getDisplayValue()) {
				me.ignoreSelection++;
				me.picker.getSelectionModel().deselectAll();
				me.ignoreSelection--;
			}

			if (isLocalMode) {
				me.doAutoSelect();
			}
			if (me.typeAhead) {
				me.doTypeAhead();
			}
		}
		return true;
	},
	
	isValid: function(){

		var me = this
		
		if (!me.allowBlank){

			if (me.wasValid){
			
				me.clearInvalid();
			}else{
			
				var check = function(){
					var rec = me.findRec( me.getValue() )

					if (rec) {
						rec = rec.data
						me.valueId = rec.id
						me.wasValid = true
						me.store.clearFilter(true);
					}else{
						me.valueId = undefined
						me.wasValid = false
						me.markInvalid(me.blankText)
					}
					me.getStore().un('load',check)
				}
				
				if (!me.getStore().isLoaded){
					me.getStore().on('load', check )
				}else{
					check()
				}
			}
			return me.wasValid
		}
		return true
	}
});
