import { Injectable, Inject } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { AlertDialog } from '../components/alert-dialog-component/alert-dialog.component';
import { firstValueFrom } from 'rxjs';
import { flattenDiagnosticMessageText } from 'typescript';
declare var $: any;

@Injectable({
  providedIn: 'root',
})

export class ModalMeessageService {

  result:boolean = false;
  constructor(
    public dialog: MatDialog) {
  }

  async confirm(msg:string): Promise<boolean> {

    const dialogRef = this.dialog.open(AlertDialog, {
      data: {
        icon: 'help_outline',
        message: msg,
        result: this.result
      }
    });
    
    dialogRef.disableClose = true;
    return await firstValueFrom(dialogRef.afterClosed())
    .then((result) => {
      return Promise.resolve(result); 
    });
  }

  async error(msg:string): Promise<boolean> {

    const dialogRef = this.dialog.open(AlertDialog, {
      data: {
        icon: 'error',
        message: msg
      }
    });

    dialogRef.disableClose = true;
    return await firstValueFrom(dialogRef.afterClosed())
    .then((result) => {
      return Promise.resolve(result); 
    });
  }

  async info(msg:string): Promise<boolean> {

    const dialogRef = this.dialog.open(AlertDialog, {
      data: {
        icon: 'done',
        message: msg
      }
    });

    dialogRef.disableClose = true;
    return await firstValueFrom(dialogRef.afterClosed())
    .then((result) => {
      return Promise.resolve(result); 
    });
  }
  
  process(msg?:string) {

    if (!msg) {
      msg = "Data loading...";
    }
    const dialogRef = this.dialog.open(AlertDialog, {
      data: {
        icon: 'spinner',
        message: msg
      }
    });
    
    dialogRef.disableClose = true;
  }

  close() {
    
    this.dialog.closeAll();
  }
}