Ext.define('C.view.Editor', {
    extend: 'Ext.window.Window',
    alias: 'widget.editor',    
    width: 700,
    height: 282,
    modal: true,
	resizable: false,
    layout: 'fit',
    items: {
        xtype: 'container',layout: 'column',
        items: [
            {

                columnWidth: 0.5,
                xtype: 'templatesgrid', height: 250
            },
            {
                xtype: 'panel', title: EditTemplatePanelTitle,
                height: 250,
                columnWidth: 0.5,
                items: {
                    xtype : 'textareafield',height: 200,width: 340, id: 'editorarea'
                },
                fbar: [
                    { type: 'button', text: ReplaceButtonName,
                        handler: function() {
							if (chsnTemplate != undefined && chsnTemplate != ''){
								Ext.getCmp('editorarea').setValue(chsnTemplate);
							} else {
								Ext.Msg.alert(Warning_Title, SelectTemplate);
							}
                        }
                    },{ type: 'button', text: AddButtonName,
                        handler: function() {
							if (chsnTemplate != undefined && chsnTemplate != ''){
								var tmp =  Ext.getCmp('editorarea').getValue();
								if (tmp!=""){ tmp+='\n' }									
								Ext.getCmp('editorarea').setValue(tmp + chsnTemplate);                            
							} else {
								Ext.Msg.alert(Warning_Title, SelectTemplate);
							}
                        }
                    },'->',{ type: 'button', text: SaveButtonName,
                        handler: function() {
                            var commntsGrid = Ext.getCmp('commentslist');							
                            commntsGrid.getStore().getAt(commentNum).set('comment', Ext.getCmp('editorarea').getValue());
							var changedRecord = commntsGrid.getStore().getAt(commentNum).data;
							changedComments[changedComments.length] = changedRecord;							
                        }
                    },{ type: 'button', text: CloseButtonName,
                        handler: function() {
							chsnTemplate = '';
                            this.up('window').close();
                        }
                    }
                ]
            }
        ]
    }, listeners : {
		beforeshow: function (editor, eOpts) {
			Ext.getCmp('editorarea').setValue(savedComment);			
       }
	}
});
