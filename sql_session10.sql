select * from classes;
select * from students;

-- Tạo view chứa thông tin sinh viên, bao gồm cả tên lớp học
create view v_student_class
as
select s.*,c.class_name from students s join classes c
on s.class_id = c.class_id;

select * from v_student_class;

-- Tạo unique index ở cột class_name trong bảng classes
create unique index uidx_classes_class_name on classes(class_name);

-- Xoá index vừa tạo (vì có sẵn khi tạo cột unique khi tạo bảng)
drop index uidx_classes_class_name on classes;

-- Tạo index cho cột full_name trong bảng students
create index idx_students_full_name on students(full_name);

-- Tạo 1 view chứa kết quả thi đấu của các đội bóng
-- Thông tin gồm: Mã đội bóng, tên đội bóng, số trận thi đấu, 
-- số trận thắng, số trận thua, số trận hoà, hệ số bàn thắng, tổng điểm.
select * from doi_bong;
select * from tt_thi_dau;

create view v_ket_qua
as
select db.ma_doi_bong,db.ten_doi_bong,count(td.ma_doi_bong) as 'Số trận thi đấu',
(select count(ma_doi_bong) from tt_thi_dau where 
ma_doi_bong=td.ma_doi_bong and so_ban_thang>so_ban_thua) as 'Số trận thắng',
(select count(ma_doi_bong) from tt_thi_dau where 
ma_doi_bong=td.ma_doi_bong and so_ban_thang<so_ban_thua) as 'Số trận thua',
(select count(ma_doi_bong) from tt_thi_dau where 
ma_doi_bong=td.ma_doi_bong and so_ban_thang=so_ban_thua) as 'Số trận hoà',
sum(td.so_ban_thang)-sum(td.so_ban_thua) as 'Hệ số bàn thắng',
sum(td.diem) as 'Tổng điểm'
from doi_bong db join tt_thi_dau td 
on db.ma_doi_bong=td.ma_doi_bong
group by db.ma_doi_bong;

select * from v_ket_qua;

-- ---------------------
select * from score;
-- Sử dụng database của session 05
-- Tạo 1 view chứa thông tin kết quả học tập của sinh viên
-- Thông tin gồm: mã sinh viên, họ tên, lớp học, tổng điểm, điểm 
-- trung bình, xếp loại
select * from students;

create view v_student_score_result
as
select st.stu_id,st.full_name,c.class_name,sum(ex.mark) as 'Total mark',
round(avg(ex.mark),1) as 'Average mark',
case when avg(ex.mark)>=9 then 'Loại xuất sắc'
when avg(ex.mark)>=8 and avg(ex.mark)<9 then 'Loại giỏi'
when avg(ex.mark)>=6.5 and avg(ex.mark)<8 then 'Loại khá'
when avg(ex.mark)>=5 and avg(ex.mark)<6.5 then 'Loại trung bình'
when avg(ex.mark)>=3.5 and avg(ex.mark)<5 then 'Loại yếu'
when avg(ex.mark)>=0 and avg(ex.mark)<3.5 then 'Loại kém' end as 'Ranking'
from students st join classes c on st.class_id=c.class_id join
(
select sc1.* from score sc1 join
(select stu_id,subject_id,max(times) as times
from score group by stu_id,subject_id) sc2
on sc1.stu_id=sc2.stu_id and sc1.subject_id=sc2.subject_id
and sc1.times=sc2.times
)ex on st.stu_id=ex.stu_id
group by st.stu_id;



-- Xử lý để lấy lần thi sau cùng theo môn của sinh viên
select sc1.* from score sc1 join
(select stu_id,subject_id,max(times) as times
from score group by stu_id,subject_id) sc2
on sc1.stu_id=sc2.stu_id and sc1.subject_id=sc2.subject_id
and sc1.times=sc2.times;

-- Sử dụng explain
explain select * from students;


explain select sc1.* from score sc1 join
(select stu_id,subject_id,max(times) as times
from score group by stu_id,subject_id) sc2
on sc1.stu_id=sc2.stu_id and sc1.subject_id=sc2.subject_id
and sc1.times=sc2.times;

/*
1) Sử dụng lại database social_network_pro để thực hành

2)Tạo một chỉ mục (index) trên cột username của bảng users.

3)Tạo một View có tên view_user_activity_2 để thống kê tổng số bài viết (total_posts) 
và tổng số bạn bè (total_friends) của mỗi người dùng. Cột total_posts được tính dựa trên 
số lượng bản ghi trong bảng posts của mỗi người dùng. Cột total_friends được tính theo trạng 
thái kết bạn là accepted trong bảng friends.

4) Hiển thị lại view trên. 

5)Viết một truy vấn kết hợp view_user_activity với bảng users để hiển thị danh sách người dùng 
(bao gồm full_name, total_posts, total_friends), chỉ bao gồm người dùng có total_posts > 0 (số bài viết lớn hơn 0), 
sắp xếp theo total_posts giảm dần (từ cao đến thấp).

Thêm một cột friend_description vào kết quả. Cột này chứa mô tả rút gọn về số bạn bè, cụ thể:
Nếu total_friends > 5, hiển thị "Nhiều bạn bè".
Nếu total_friends từ 2 đến 5, hiển thị "Vừa đủ bạn bè".
Nếu total_friends < 2, hiển thị "Ít bạn bè".
Thêm một cột post_activity_score (điểm hoạt động bài viết) với công thức:
Nếu total_posts > 10, post_activity_score = total_posts * 1.1 (tăng 10%).
Nếu total_posts từ 5 đến 10, post_activity_score = total_posts.
Nếu total_posts < 5, post_activity_score = total_posts * 0.9 (giảm 10%).
*/
select * from users;
select * from posts;
select * from friends;
create index IDX_username on users(username);

-- -----------
create view view_user_activity_2
as
select us.full_name,count(p.post_id) as 'Total posts',
count(f.friend_id) as 'Total friends'
from users us join posts p on us.user_id=p.user_id
join friends f on us.user_id = f.user_id
where f.status = 'accepted'
group by us.user_id;

-- -----------
create view view_user_activity
as
select us.full_name,count(p.post_id) as 'Total posts',
count(f.friend_id) as 'Total friends'
from users us join posts p on us.user_id=p.user_id
join friends f on us.user_id = f.user_id
group by us.user_id 
having count(p.post_id)>0
order by count(p.post_id) desc;

select * from view_user_activity;

-- ---------------------
alter view view_user_activity
as
select us.full_name,count(p.post_id) as 'Total posts',
count(f.friend_id) as 'Total friends',
case when count(f.friend_id)>5 then 'Nhiều bạn bè'
when count(f.friend_id)>=2 and count(f.friend_id)<=5 then 'Vừa đủ bạn bè'
when count(f.friend_id)<2 then 'Its bạn bè' end as 'friend_description',
case when count(p.post_id)>10 then count(p.post_id)*1.1
when count(p.post_id)>=5 and count(p.post_id)<=10 then count(p.post_id)
when count(p.post_id)<5 then count(p.post_id)*0.9 end as 'post_activity_score'
from users us join posts p on us.user_id=p.user_id
join friends f on us.user_id = f.user_id
group by us.user_id 
having count(p.post_id)>0
order by count(p.post_id) desc;
