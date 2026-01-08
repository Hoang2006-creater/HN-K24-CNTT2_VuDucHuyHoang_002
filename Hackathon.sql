create database hackathon;

use hackathon;

-- Bảng customers/ Khách hàng
create table customers(
	customer_id VARCHAR(10) primary key,
    full_name VARCHAR(100) not null,
    phone VARCHAR(15) not null unique,
    address varchar(200) not null
);

-- Bảng InsuranceAgents/(Nhân viên bảo hiểm)
create table InsuranceAgents(
	agent_id varchar(10) primary key,
    full_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    years_of_experience int check(years_of_experience>=0),
    commission_rate decimal(5,2) check(commission_rate>=0)
);

-- Bảng Policies/(Hợp đồng bảo hiểm)
create table Policies(
	policy_id int primary key Auto_Increment,
    customer_id varchar(10),
    agent_id VARCHAR(10),
    start_date TIMESTAMP not null,
   end_date  TIMESTAMP not null,
   status enum('Active','Expired','Cancelled'),
   foreign key (customer_id) references customers(customer_id),
   foreign key (agent_id) references InsuranceAgents(agent_id)
);

-- Bảng ClaimPayments/(Chi trả bồi thường)
	create table ClaimPayments(
	payment_id int primary key auto_increment,
	policy_id int,
	payment_method varchar(50) not null,
	payment_date timestamp  DEFAULT CURRENT_TIMESTAMP,
	amount decimal(15,2) check(amount>=0),
    foreign key (policy_id) references Policies(policy_id)
    );
    
-- Chèn dữ liệu 
-- Bảng customers
insert into customers values
		('C001','Nguyen Van An','0912345678','Hanoi,Vietnam'),
		('C002','Tran Thi Binh','0923456789','Ho Chi Minh,Vietnam'),
        ('C003','Le Minh Chau','0934567890','Da Nang,Vietnam'),
        ('C004','Pham Hoang Duc','0945678901','Can Tho,Vietnam'),
        ('C005','Vu Thi Hoa',0956789012,'Hai Phong,Vietnam');
-- Bảng InsuranceAgents
insert into InsuranceAgents values
		('A001','Nguyen Van Minh','Mien Bac',10,5.50),
        ('A002','Tran Thi Lan','Mien Nam',15,7.00),
        ('A003','Le Hoang Nam','Mien Trung',8,4.50),
        ('A004','Pham Quang Huy','Mien Tay',20,8.00),
        ('A005','Vu Thi Mai','Mien Bac',5,3.50);
        
-- Bảng Policies
insert into Policies values
	(1,'C001','A001','2024-01-01 08:00:00','2025-01-01 08:00:00','Active'),
    (2,'C002','A001','2024-02-01 09:30:00','2025-02-01 09:30:00','Active'),
    (3,'C003','A001','2023-03-02 10:00:00','2024-03-02 10:00:00','Cancelled'),
    (4,'C004','A001','2024-05-02 14:00:00','2025-05-02 14:00:00','Active'),
    (5,'C005','A001','2024-06-03 15:30:00','2025-06-03 15:30:00','Expired');
  
-- Bảng ClaimPayments 
insert into ClaimPayments values
	(1,1,'Bank Transfer','2024-05-01 08:45:00',5000000.00),
    (2,2,'Bank Transfer','2024-06-01 10:00:00',7500000.00),
    (3,4,'Cash','2024-08-02 15:00:00',2000000.00),
    (4,1,'Bank Transfer','2024-09-04 11:00:00',3000000.00),
    (5,3,'Credit Card','2023-10-05 14:00:00',1500000.00);

-- Thay đổi địa chỉ khách hàng
update Customers 
set address ='District 1, Ho Chi Minh City'
where customer_id ='C002';

-- Đổi trạng thái nhân viên
update InsuranceAgents 
set years_of_experience = 12 
where agent_id = 'A001';

update InsuranceAgents 
set commission_rate = 7.00 
where agent_id = 'A001';

-- Xóa dữ liệu có điều kiện
	delete from Policies where status="Cancelled" and start_date < "2024-06-15";
    
-- Phần 2 Truy vấn dữ liệu cơ bản
-- Liệt kê danh sách các nhân viên bảo hiểm gồm: agent_id, full_name, region có số năm kinh nghiệm (years_of_experience) trên 8 năm. 
	select agent_id ,full_name,region from InsuranceAgents
    where years_of_experience>8;

-- Lấy thông tin customer_id, full_name, phone của những khách hàng có tên chứa tên khóa
	select customer_id,full_name,phone from Customers
    where full_name like ('Nguyen%');

-- Hiển thị danh sách tất cả các hợp đồng gồm: policy_id, start_date, status, sắp xếp theo ngày bắt đầu (start_date) giảm dần.
	select * from Policies 
	order by start_date desc;

-- Lấy thông tin 3 bản ghi đầu tiên trong bảng ClaimPayments có phương thức thanh toán là 'Bank Transfer'.
	select * from ClaimPayments 
    where payment_method = 'Bank Transfer'
    limit 3;
-- Hiển thị thông tin gồm mã nhân viên (agent_id) và tên nhân viên (full_name) từ bảng InsuranceAgents, bỏ qua 2 bản ghi đầu tiên và lấy 3 bản ghi tiếp theo (LIMIT và OFFSET).
	select agent_id,full_name from InsuranceAgents
    limit 3 offset 2;
    
-- Phần 3: Truy vấn dữ liệu nâng cao 
-- 11. Hiển thị danh sách hợp đồng gồm: policy_id, customer_name (từ bảng Customers), agent_name (từ bảng InsuranceAgents) và status.
	 select Policies.policy_id, Customers.full_name, InsuranceAgents.full_name,Policies.status 
	 from Customers
	 inner join Policies on Customers.customer_id=Policies.customer_id
     inner join InsuranceAgents on Policies.agent_id=InsuranceAgents.agent_id
     having Policies.status = 'Active';
     
-- 12. Liệt kê tất cả các nhân viên trong hệ thống gồm: agent_id, full_name và policy_id tương ứng. Kết quả phải bao gồm cả những nhân viên chưa từng ký hợp đồng nào
     Select InsuranceAgents.agent_id,InsuranceAgents.full_name,Policies.policy_id
     from InsuranceAgents 
     left join Policies on InsuranceAgents.agent_id=Policies.agent_id;
-- 13.  Tính tổng tiền bồi thường (SUM(amount)) theo từng phương thức thanh toán(payment_method). Kết quả hiển thị 2 cột: payment_method và Total_Payout.
select  payment_method  ,sum(amount) as Total_Payout
from ClaimPayments
group by payment_method;
 
 -- 14. Thống kê số lượng hợp đồng mà mỗi nhân viên đã ký. Hiển thị agent_id, full_name và Total_Policies. Chỉ hiện những nhân viên có từ 1 hợp đồng trở lên.
select agent_id,full_name  from InsuranceAgents
where agent_id in (select distinct agent_id from Policies);

 -- 15.Lấy thông tin chi tiết các nhân viên (agent_id, full_name, commission_rate) có mức hoa hồng cao hơn mức hoa hồng trung bình của tất cả các nhân viên.
 select * from InsuranceAgents 
where commission_rate >
	(select avg(commission_rate) from InsuranceAgents);
    
-- 16. Hiển thị customer_id và full_name của những khách hàng đã từng có yêu cầu bồi thường (Claim) với số tiền lớn hơn 5.000.000
	select customers.customer_id, customers.full_name
    from customers 
    inner join Policies on Policies.customer_id = Customers.customer_id
    inner join ClaimPayments on ClaimPayments.policy_id=Policies.policy_id
    where ClaimPayments.amount >5000000;
    
-- 17. Hiển thị thông tin tổng hợp gồm: policy_id, customer_name, agent_name, payment_method và amount của tất cả các đợt chi trả bồi thường.
select ClaimPayments.policy_id, Customers.full_name as customer_name,InsuranceAgents.full_name as agent_name,ClaimPayments.payment_method,ClaimPayments.amount
from ClaimPayments
inner join Policies on ClaimPayments.policy_id=Policies.policy_id
inner join InsuranceAgents on InsuranceAgents.agent_id=InsuranceAgents.agent_id
inner join customers on Customers.customer_id = Policies.customer_id;