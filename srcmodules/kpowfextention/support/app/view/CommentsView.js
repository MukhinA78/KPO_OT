Ext.define('C.view.CommentsView', {
    extend: 'Ext.grid.Panel',
    id: 'commentslist',
    alias: 'widget.commentslist',
    store: 'CommentsStore',
	emptyText : GridEmptyText,
    width: '100%',
	maxWidth: 1024,
    selType: 'cellmodel',
	margin: '15 0 0 0',
	disabled: isNotAssigned,
    frame: true,	
    columns: [
        {xtype: 'rownumberer'},
        {
            text: FileNameColumnHeader,
            flex: 1,
            sortable: false,
            hideable: false,
            dataIndex: 'fileName',
            renderer: function (value) {					
				return Ext.String.format('<div title="{0}"; style="word-wrap: break-word; word-break: break-all; white-space: normal !important">{0}</div>', value);				
            }
        },
        {
            text: RemarksColumnHeader,
			flex: 1,
            dataIndex: 'comment',
            renderer: function (value) {
                return Ext.String.format('<div title="{0}" style="white-space: normal !important">{0}</div>', value);
//                return Ext.String.format('<textarea rows="5" cols="71" style="resize: none" disabled>{0}</textarea>', value);
            }
        },
        {
            xtype: 'actioncolumn',
            width: 30,
            sortable: false,
            menuDisabled: true,
            items: [
                {
                    icon: img+'kpowfextention/edit.gif',
                    tooltip: EditActionButtonToolTip,
                    handler: function (grid, rowIndex, colIndex) {
                        this.up('grid').fireEvent('oneditcomment', grid, rowIndex, colIndex);
                    }
                }
            ]
        }
    ],
    initComponent: function () {
        this.addEvents('oneditcomment');
		this.addEvents('onShowMessage');
        this.callParent(arguments);
    },
    fbar: [
        { type: 'button', text: SaveButtonName,
            handler: function () {
				var commentsGrid = Ext.getCmp('commentslist');
                var store = commentsGrid.getStore(); 
				Ext.Ajax.request({
					method: 'POST',					
					params: {
						func : 'kpowfextention.updateDocumentsRemarksValues',
						"workID" : workID,
						"taskID" : taskID,
						"value"	: Ext.JSON.encode( changedComments ) 
					},
					url: urlPrefix,
					success: function(response){			
						
						var res = eval( '(' + response.responseText + ')' );															
						if( res.OK ){
							changedComments = [];
							if ( res.warning ){
								commentsGrid.fireEvent('onShowMessage', Warning_Title, res.warnMsg, Ext.MessageBox.WARNING);								
							} else {
								commentsGrid.fireEvent('onShowMessage', OK_Title, OK_Text, Ext.MessageBox.INFO);
								//Ext.Msg.alert( OK_Title, OK_Text );
							}
							store.load();
							commentsGrid.updateLayout();
							
						} else{
							changedComments = [];
							commentsGrid.fireEvent('onShowMessage', Error_Title, Error_Text, Ext.MessageBox.ERROR);
							//Ext.Msg.alert( Error_Title, Error_Text );
							store.load();
							commentsGrid.updateLayout();
						}
					},
					failure: function(response, opts) {
						changedComments = [];
						store.load();
						commentsGrid.updateLayout();
						commentsGrid.fireEvent('onShowMessage', Error_Title, ServerSideErrorMsg + response.status, Ext.MessageBox.ERROR);
						//Ext.Msg.alert( Error_Title, ServerSideErrorMsg + response.status );
					}
				});			
            }
        },'-',
        { type: 'button', text: CancelButtonName,
            handler: function () {
                if (commentNum != undefined && savedComment != undefined){
                    var commentsGrid = Ext.getCmp('commentslist');
                    commentsGrid.getStore().getAt(commentNum).set('comment', savedComment);
                    commentsGrid.getView().refresh();
                }
            }
        }
    ]
});



    