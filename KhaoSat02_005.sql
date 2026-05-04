create database khao_sat02;
use khao_sat02;

create table Teams(
	team_id varchar(5) primary key, 
    team_name varchar(100) not null unique,
    stadium varchar(100) not null, 
    coach varchar(100) not null,
    market_value decimal(15,2) not null,
    status varchar(20) not null check(status in ('Active', 'Suspended', 'Relegated')) 
);

create table Players(
	player_id varchar(5) primary key, 
    full_name varchar(100) not null,
    position varchar(50) not null check(position in ('Tiền đạo', 'Tiền vệ', 'Hậu vệ', 'Thủ môn')),
    nationality varchar(50) not null,
    team_id varchar(5) not null,
    salary decimal(15,2) not null,
    foreign key (team_id) references Teams(team_id)
); 

create table Matches(
	match_id int auto_increment primary key,
    team_id varchar(5) not null,
    opponent_name varchar(100) not null,
    match_date datetime not null,
    ticket_sold int,
    foreign key(team_id) references Teams(team_id)
); 

create table Statistics(
	stat_id int auto_increment primary key,
    match_id int not null,
    player_id varchar(5) not null,
    goals int not null,
    assists int not null,
    foreign key(match_id) references Matches(match_id),
	foreign key(player_id) references Players(player_id),
	unique(match_id, player_id)
); 

-- Thêm ràng buộc cho cột market_value: giá trị đội hình phải lớn hơn 0.
alter table Teams
modify market_value decimal(15,2) not null check(market_value > 0);

-- Thiết lập giá trị mặc định cho cột status là 'Active'.
alter table Teams
modify status varchar(20) not null check(status in ('Active', 'Suspended', 'Relegated')) default 'Active';

-- Thêm cột birth_year (INT) vào bảng Players.
alter table Players
add birth_year int;

-- -------------------------------------------------------------------------------
-- Chèn dữ liệu cho 4 bảng
insert into Teams(team_id, team_name, stadium, coach, market_value, status) 
values	('T01', 'Manchester City', 'Etihad', 'Pep Guardiola', 1200000000.00, 'Active'), 
		('T02', 'Arsenal', 'Emirates', 'Mikel Arteta', 1100000000.00, 'Active'), 
		('T03', 'Liverpool', 'Anfield', 'Arne Slot', 900000000.00, 'Active'), 
		('T04', 'Manchester United', 'Old Trafford', 'Erik ten Hag', 850000000.00, 'Suspended'), 
		('T05', 'Chelsea', 'Stamford Bridge', 'Enzo Maresca', 950000000.00, 'Active');    

insert into Players(player_id, full_name, position, nationality, team_id, salary, birth_year) 
values	('P01', 'Erling Haaland', 'Tiền đạo', 'Na Uy', 'T01', 400000.00, 2000), 
		('P02', 'Bukayo Saka', 'Tiền vệ', 'Anh', 'T02', 300000.00, 2001), 
		('P03', 'Mohamed Salah', 'Tiền đạo', 'Ai Cập', 'T03', 350000.00, 1992), 
		('P04', 'Bruno Fernandes', 'Tiền vệ', 'Bồ Đào Nha', 'T04', 250000.00, 1994), 
		('P05', 'Cole Palmer', 'Tiền đạo', 'Anh', 'T05', 150000.00, 2002);  

insert into Matches(match_id, team_id, opponent_name, match_date, ticket_sold) 
values	(1, 'T01', 'Arsenal', '2025-11-10 20:00:00', 55000), 
		(2, 'T03', 'Manchester United', '2025-11-12 18:30:00', 60000), 
		(3, 'T05', 'Manchester City', '2025-11-15 22:00:00', 40000), 
		(4, 'T02', 'Liverpool', '2025-12-01 21:00:00', 60000);


insert into	Statistics(stat_id, match_id, player_id, goals, assists) 
values	(1, 1, 'P01', 2, 0),
		(2, 1, 'P02', 1, 1), 
		(3, 2, 'P03', 1, 0), 
		(4, 3, 'P01', 1, 0),
		(5, 3, 'P05', 0, 1); 
        
-- ----------------------------------------------------------------------------------------------
-- Cập nhật coach của đội bóng 'T04' thành 'Ruud van Nistelrooy'.
update Teams 
set coach = 'Ruud van Nistelrooy'
where team_id = 'T04';

-- Tăng lương tuần (salary) thêm 10% cho tất cả cầu thủ có quốc tịch 'Anh'.
update Players
set salary = salary * 1.1
where nationality = 'Anh';

-- Xóa các thống kê (Statistics) của cầu thủ không ghi bàn và không kiến tạo (goals = 0 và assists = 0).
delete from Statistics
where goals = 0 and assists = 0;

-- Cập nhật status của các đội bóng có giá trị đội hình dưới 900,000,000 thành 'Relegated'.
update Teams
set status = 'Relegated'
where market_value < 900000000;

-- Cập nhật ticket_sold thành 0 cho các trận đấu diễn ra trong tháng 11/2025 mà số vé đang để trống (NULL). 
update Matches
set ticket_sold = 0
where match_date between '2025-11-01 00:00:00' and '2025-11-30 00:00:00';

-- --------------------------------------------------------------------------------------------------
-- Cơ bản
-- 1. Liệt kê các cầu thủ có mức lương tuần từ 200,000 đến 400,000 Euro.
select *
from Players
where salary between 200000 and 400000;

-- 2. Lấy full_name, position của cầu thủ có họ 'b'.
select full_name, position
from Players
where full_name like 'b%';

-- 3. Hiển thị team_name, stadium, sắp xếp theo market_value giảm dần.
select team_name, stadium, market_value
from Teams
order by market_value desc;

-- 4. Lấy ra 3 cầu thủ trẻ nhất (dựa trên birth_year).
select *
from Players
order by birth_year desc
limit 3;

-- 5. Hiển thị danh sách các trận đấu diễn ra trong tháng 11/2025.
select *
from Matches
where match_date between '2025-11-01 00:00:00' and '2025-11-30 00:00:00';

-- 6. Tìm đội bóng có tên bắt đầu bằng 'Man' hoặc kết thúc bằng 'City'.
select *
from Teams
where team_name like 'Man%' 
or team_name like '%City';

-- 7. Lấy thông tin cầu thủ có số bàn thắng trong một trận đấu từ 1 đến 3 bàn.
select p.player_id, p.full_name, p.birth_year, p.position, p.nationality, p.team_id, p.salary 
from Players p
join Statistics s on s.player_id = p.player_id
where goals between 1 and 3;

-- 8. Sắp xếp danh sách đội bóng theo tên sân vận động (stadium) từ A-Z..
select *
from Teams
order by stadium asc;

-- Nâng cao
-- 1. Hiển thị match_id, full_name (cầu thủ), goals, match_date của các cầu thủ thuộc quốc tịch 'Na Uy'.
select m.match_id, full_name, goals, m.match_date
from Matches m
join Statistics s on s.match_id = m.match_id
join Players p on s.player_id = p.player_id
where nationality = 'Na Uy';

-- 2. Thống kê mỗi quốc tịch (nationality) hiện có bao nhiêu cầu thủ trong giải đấu.
select nationality, count(player_id) as 'Số cầu thủ'
from Players
group by nationality;

-- 3. Liệt kê tên đội bóng và tổng số trận đấu mà họ đã tham gia với tư cách là đội chủ nhà (hiển thị cả đội chưa đá trận chủ nhà nào).
select t.team_name, count(m.match_id) as 'Tổng số trận'
from Teams t
left join Matches m on m.team_id = t.team_id
group by t.team_id;

-- 4. Tìm các cầu thủ chưa từng ghi bàn hoặc kiến tạo trong bất kỳ trận đấu nào.
select p.player_id, p.full_name, s.goals, s.assists
from Players p
join Statistics s on s.player_id = p.player_id
where s.goals = 0
or s.assists = 0;

-- 5. Tính tổng số tiền lương tuần mà mỗi đội bóng phải chi trả (dựa trên danh sách cầu thủ hiện có).
select t.team_name, sum(p.salary) as 'Tổng lương tuần'
from Teams t
join Players p on p.team_id = t.team_id
group by t.team_id;

-- 6. Hiển thị tên các cầu thủ đã từng ghi bàn trong từ 2 trận đấu khác nhau trở lên.
select p.full_name
from Players p
join Statistics s on s.player_id = p.player_id
join Matches m on s.match_id = m.match_id
where goals > 0
group by p.player_id
having count(m.match_id) >= 2;

-- 7. Tìm cầu thủ có mức lương tuần cao nhất giải đấu.
select *
from Players 
where salary in (
	select max(salary)
    from Players 
);

-- 8. Liệt kê thông tin các trận đấu có sự tham gia của đội 'Manchester City' và có số vé bán ra trên 50,000.  
select * 
from Matches m
inner join Teams t on m.team_id = t.team_id
where t.team_name = 'Manchester City'
and m.ticket_sold > 50000; 