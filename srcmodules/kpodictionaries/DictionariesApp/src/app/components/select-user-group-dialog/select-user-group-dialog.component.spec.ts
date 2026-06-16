import { ComponentFixture, TestBed } from '@angular/core/testing';

import { SelectUserGroupDialogComponent } from './select-user-group-dialog.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: SelectUserGroupDialogComponent;
  let fixture: ComponentFixture<SelectUserGroupDialogComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [SelectUserGroupDialogComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(SelectUserGroupDialogComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
