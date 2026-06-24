class Challan {
final int? id;
final String challanNo;
final String date;
final String customerName;
final String material;
final String vehicleNo;
final String remarks;

Challan({
this.id,
required this.challanNo,
required this.date,
required this.customerName,
required this.material,
required this.vehicleNo,
required this.remarks,
});

Map<String, dynamic> toMap() {
return {
'id': id,
'challan_no': challanNo,
'date': date,
'customer_name': customerName,
'material': material,
'vehicle_no': vehicleNo,
'remarks': remarks,
};
}

factory Challan.fromMap(Map<String, dynamic> map) {
return Challan(
id: map['id'],
challanNo: map['challan_no'] ?? '',
date: map['date'] ?? '',
customerName: map['customer_name'] ?? '',
material: map['material'] ?? '',
vehicleNo: map['vehicle_no'] ?? '',
remarks: map['remarks'] ?? '',
);
}
}
