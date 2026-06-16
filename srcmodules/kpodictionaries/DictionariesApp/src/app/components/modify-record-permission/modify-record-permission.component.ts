/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { CdkDrag, CdkDragHandle } from '@angular/cdk/drag-drop';
import { MatTooltipModule } from '@angular/material/tooltip';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';
import { SelectUserGroupDialogComponent } from '../select-user-group-dialog/select-user-group-dialog.component';

declare var $: any;

@Component({
  selector: 'app-modify-record-permission',
  imports: [
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatTableModule,
    SelectUserGroupDialogComponent, CdkDrag, CdkDragHandle, MatTooltipModule],
  templateUrl: './modify-record-permission.component.html',
  styleUrl: './modify-record-permission.component.css'
})
export class ModifyRecordPermissionComponent { 

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;
  @Input() record: any = null;
  @Input() columns: any = null;
  @Input() columnsDef: any = null;
  @Input() pk: any = null;

  @ViewChild('selectUserGroupDialog') selectUserGroupDialog: SelectUserGroupDialogComponent;

  permissionData:any = new MatTableDataSource<any>();
  workFinished: boolean = false;
  public dataChanged: boolean = false;
  permissionsColumns: string[] = ['RoleType', 'RoleName', 'Delete'];
  selection = new SelectionModel<any>(false, []);
  type: string = "new";

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();

  add() {
    this.selectUserGroupDialog.open("Select User/Group")
    .then((role) => {
      if (role.id <=0) {
        
        return;
      }
      this.modalMeessageService.process();
      return this.controllerService.addPermissionForRecord(
        this.dictionary.id,
        this.record[this.pk],
        role.id,
        role.name
      )
      .then((res:any) => {
        this.modalMeessageService.close();
        if (!res.ok) {

          throw new Error(res.errMsg);
        }

        this.selectUserGroupDialog.close();
        this.init()
        .finally(() => {

          this.modalMeessageService.info("Permission successfully added.");
        })
      })
      .catch((err:any) => {

        this.modalMeessageService.error(err.message);
      })
    })
  }

  deleteRow() {

    setTimeout(() => {

      this.remove();
    }, 200);
  }

  remove() {
    
    if (this.selection.isEmpty()) {

      this.modalMeessageService.error("Record isn't selected.");
      return;
    }
    this.modalMeessageService.confirm("Are you shure?")
    .then((ok:any) => {
      
      if (!ok) {

        return;
      }

      this.modalMeessageService.process();
      return this.controllerService.delPermissionsForRecord(
        this.selection.selected[0].DictionaryID,
        this.selection.selected[0].RecordID,
        this.selection.selected[0].RoleID
      )
      .then((res:any) => {
        if (res.ok) {
          this.modalMeessageService.close();
          this.init()
          .finally(() => {

            this.modalMeessageService.info("Record successfully deleted.");
          })
        } else {
          throw new Error(res.errMsg);
        }
      })
      .catch((err:any) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err.message);
      })
    })
  }

  open(title:string): Promise<boolean> {

    this.title = title;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;
    this.permissionData.data  = [];

    return this.init()
    .finally(() => {
      this.modalMeessageService.close();
      return new Promise((resolve, reject) => {

        var interval = setInterval(() => {
          if (this.workFinished == true) {

            clearInterval(interval);
            return resolve(this.dataChanged);
          }
        }, 100);
      });
    })
  }

  init() {
    
    this.modalMeessageService.process();
    if(!this.record) {
      return Promise.resolve(false);
    }
    return this.controllerService.getPermissionsForRecord(this.dictionary.id,this.record[this.pk])
      .then((res:any) => {
        this.modalMeessageService.close();
        this.selection = new SelectionModel<any>(false, []); 
        this.permissionData = new MatTableDataSource<any>(res.data);
        return Promise.resolve(true);
      })
      .catch((err:any) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err.message);
      });
  }

  close() {
    this.workFinished = true
    this.isOpen = false;
  }
}
