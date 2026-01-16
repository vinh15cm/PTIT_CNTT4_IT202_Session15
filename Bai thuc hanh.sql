/*
 * DATABASE SETUP - SESSION 15 EXAM
 * Database: StudentManagement
 */

DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 2. SEED DATA
-- =============================================




-- câu 1 :
DELIMITER //

drop trigger if exists tg_CheckScore//
create trigger tg_CheckScore
before insert on Grades
for each row
begin
  if new.Score < 0 then
    set new.Score = 0;
  elseif new.Score > 10 then
    set new.Score = 10;
  end if;
end//

DELIMITER ;


-- Câu 2 (Transaction thêm SV02 + cập nhật nợ 5,000,000)
start transaction;

insert into Students (StudentID, FullName)
values ('SV02', 'Ha Bich Ngoc');

update Students
set TotalDebt = 5000000
where StudentID = 'SV02';

commit;


-- Chuẩn bị dữ liệu mẫu tối thiểu để test Câu 3 & 4
-- Tạo SV01 để làm bài đóng học phí
insert into Students (StudentID, FullName, TotalDebt)
VALUES ('SV01', 'Nguyen Van A', 3000000)
on duplicate key update FullName=VALUES(FullName);

-- Tạo 1 môn học + 1 bản ghi điểm để test update
insert into Subjects (SubjectID, SubjectName, Credits)
VALUES ('MH01', 'SQL', 3)
on duplicate key update SubjectName=VALUES(SubjectName), Credits=VALUES(Credits);

insert into Grades (StudentID, SubjectID, Score)
VALUES ('SV01', 'MH01', 7.50)
on duplicate key update Score=VALUES(Score);


-- câu 3 (Trigger tg_LogGradeUpdate – AFTER UPDATE)
DELIMITER //

drop trigger if exists tg_LogGradeUpdate//
create trigger tg_LogGradeUpdate
after update on Grades
for each row
begin
  if not (old.Score <=> new.Score) then
    insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate)
    VALUES (old.StudentID, old.Score, new.Score, now());
  end if;
end//

DELIMITER ;
-- test trigger log
update Grades
set Score = 9.00
where StudentID = 'SV01' and SubjectID = 'MH01';

select * from GradeLog order by LogID DESC;


-- câu 4 :(Transaction & Procedure: sp_PayTuition cho SV01 trả 2,000,000)
DELIMITER //

drop procedure if exists sp_PayTuition//
create procedure sp_PayTuition()
begin
  declare v_new_debt decimal(10,2);

  start transaction;

  update Students
  set TotalDebt = TotalDebt - 2000000
  where StudentID = 'SV01';

  -- Lấy nợ mới
  select TotalDebt into v_new_debt
  from Students
  where StudentID = 'SV01'
  for update;

  if v_new_debt < 0 then
    rollback;
  else
    commit;
  end if;
end//

DELIMITER ;

-- kiểm tra 
call sp_PayTuition();
select * from Students where StudentID = 'SV01';




