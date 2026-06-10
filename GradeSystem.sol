// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract GradeSystem {
    address public teacher; // 合約管理員（教師） [4]

    // 定義成績紀錄結構 (參考來源 [3] 的 HistoryRecord)
    struct GradeRecord {
        string course;      // 課程名稱
        uint256 score;     // 成績
        uint256 timestamp; // 時間戳記
        address operator;  // 登錄者地址
    }

    // 定義學生資料結構 (參考來源 [3] 的 Product)
    struct Student {
        string studentId;
        string name;
        GradeRecord[] grades; // 學生的所有成績紀錄
        bool exists;
    }

    mapping(string => Student) private students;
    string[] public studentList;

    // 權限控制：只有教師可以新增成績 
    modifier onlyTeacher() {
        require(msg.sender == teacher, "Only teacher can perform this action");
        _;
    }

    constructor() {
        teacher = msg.sender; // 部署合約的人即為教師
    }

    // 功能一：新增或更新學生成績 
    function addGrade(
        string memory _id, 
        string memory _name, 
        string memory _course, 
        uint256 _score
    ) public onlyTeacher {
        if (!students[_id].exists) {
            students[_id].studentId = _id;
            students[_id].name = _name;
            students[_id].exists = true;
            studentList.push(_id);
        }

        // 新增一筆成績紀錄 (Append-only 概念 [5])
        students[_id].grades.push(GradeRecord({
            course: _course,
            score: _score,
            timestamp: block.timestamp,
            operator: msg.sender
        }));
    }

    // 功能二：查詢學生成績 
    function getStudentGrades(string memory _id) public view returns (string memory, GradeRecord[] memory) {
        require(students[_id].exists, "Student does not exist");
        return (students[_id].name, students[_id].grades);
    }
}
