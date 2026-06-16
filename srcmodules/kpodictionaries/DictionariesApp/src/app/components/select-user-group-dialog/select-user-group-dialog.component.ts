/**
 * Компонент для редактирования/добавления записи справочника.
*/
import { Component, Input, Output, EventEmitter, ViewChild } from '@angular/core';
import { CommonModule } from "@angular/common";
import { FormsModule } from '@angular/forms';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { SelectionModel } from '@angular/cdk/collections';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';

import { MatInputModule } from '@angular/material/input';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatButtonModule } from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatPaginator, MatPaginatorModule } from '@angular/material/paginator';
import { CdkDrag, CdkDragHandle } from '@angular/cdk/drag-drop';
import { MatTooltipModule } from '@angular/material/tooltip';

import { WindowService } from '../../services/windowService';
import { ControllerService } from '../../services/controllerService';
import { ModalMeessageService } from '../../services/modalMeessageService';

declare var $: any;

@Component({
  selector: 'app-select-user-group-dialog',
  imports: [
    MatIconModule,
    CommonModule,
    FormsModule,
    MatToolbarModule,
    MatButtonModule,
    MatInputModule,
    MatSlideToggleModule,
    MatTableModule,
    MatProgressSpinnerModule,
    MatPaginator,
    MatPaginatorModule, CdkDrag, CdkDragHandle, MatTooltipModule],
  templateUrl: './select-user-group-dialog.component.html',
  styleUrl: './select-user-group-dialog.component.css'
})
export class SelectUserGroupDialogComponent {

  @Input() title: string = '';
  @Input() isOpen: boolean = false;
  @Input() dictionary: any = null;
  @Input() record: any = null;
  @Input() columns: any = null;
  @Input() columnsDef: any = null;
  @Input() pk: any = null;

  filterValue:string = "";
  limitOnPage:number = 20;
  totalCount:number = 20;
  page:number = 0;
  @ViewChild('userGroupPaginator') userGroupPaginator: MatPaginator;
  resourcesLoaded:boolean = false;
  userDataSource:any = new MatTableDataSource<any>();
  usersDataColumns: any[] = [{"dataIndex":"name_formatted", "text":"Full Name", "fVal":""}, {"dataIndex":"name", "text":"Name", "fVal":""}, {"dataIndex":"type", "text":"Type", "fVal":""}];
  usersDisplayedColumns: any[] = ["type", "name_formatted", "name"];
  workFinished: boolean = false;
  public dataChanged: boolean = false;
  selection = new SelectionModel<any>(false, []);
  roleData:Role = {id:-1, name:""};

  constructor(
    public windowService: WindowService, 
    public modalMeessageService: ModalMeessageService,
    public controllerService: ControllerService) {
    
  }

  @Output() closeEvent = new EventEmitter<void>();

  open(title:string): Promise<Role> {

    this.roleData= {id:-1, name:""};
    this.title = title;
    this.isOpen = true;
    this.dataChanged = false;
    this.workFinished = false;
    this.userDataSource.data  = [];
    this.userDataSource.paginator = this.userGroupPaginator;
    this.filterValue = "";
    return this.init()

    .finally(() => {
      this.modalMeessageService.close();
      return new Promise((resolve, reject) => {

        return resolve(this.roleData);
      });
    })
  }

  applyFilter(event: any) {
   
    this.resourcesLoaded = true;
    this.filterValue = event.target.value;
    return this.controllerService.getUsers(this.filterValue)
      .then((res:any) => {
        
        this.resourcesLoaded = false;
        this.userDataSource.data = res.data.data;
        this.totalCount = res.data.total_count;
        this.page = res.data.page - 1;
      })
      .catch((err:any) => {
       this.modalMeessageService.error(err.message);
      });
  }

  handlePageEvent(event:any) {

    this.limitOnPage = event.pageSize;
    if (event.pageIndex == 0) {
      this.page = 0;
    } else if (Math.round(event.length/event.pageSize) == event.pageIndex ||
               Math.round(event.length/event.pageSize) - 1 == event.pageIndex) {
      this.page = event.pageIndex;
    } else {
      
      this.page = (event.previousPageIndex<event.pageIndex) ? this.page + 1 : this.page - 1;
    }
    
    this.init();
  }

  init() {
    this.modalMeessageService.process();
    return this.controllerService.getUsers(this.filterValue, this.page + 1, this.limitOnPage)
      .then((res:any) => {

        this.userDataSource.data = res.data.data;
        this.totalCount = res.data.total_count;
        this.page = res.data.page - 1;
        this.limitOnPage = res.data.limit;
        this.modalMeessageService.close();
        return new Promise((resolve, reject) => {

          var interval = setInterval(() => {
            if (this.workFinished == true) {

              clearInterval(interval);
              return resolve(this.roleData);
            }
          }, 100);
        });
      })
      .catch((err:any) => {
        this.modalMeessageService.close();
        this.modalMeessageService.error(err.message);
      });
  }

  select() {

    if (!this.selection.isEmpty()) {

      this.workFinished = true;
      this.roleData = {id:this.selection.selected[0].id, name:this.selection.selected[0].name_formatted};
    } else {

      this.modalMeessageService.error("No directory entry selected.");
      return;
    }
  }

  close() {
    this.roleData= {id:-1, name:""};
    this.workFinished = true
    this.isOpen = false;
  }
}
export interface Role {
    id:number;
    name: string;
}
