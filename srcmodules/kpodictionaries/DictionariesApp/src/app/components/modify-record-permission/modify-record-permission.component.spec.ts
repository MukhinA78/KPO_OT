import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ModifyRecordPermissionComponent } from './modify-record-permission.component';

describe('ModifyDictionaryRecordComponent', () => {
  let component: ModifyRecordPermissionComponent;
  let fixture: ComponentFixture<ModifyRecordPermissionComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [ModifyRecordPermissionComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(ModifyRecordPermissionComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
