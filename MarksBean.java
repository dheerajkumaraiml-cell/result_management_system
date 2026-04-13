package com.mycompany.project2;

import java.io.Serializable;

/**
 * JavaBean: stores marks components, computes weighted total percentage and grade.
 *
 * Weightage:
 *   Attendance      → max 10  → 10%
 *   Surprise Test   → max 20  → 15%
 *   MST             → max 30  → 25%
 *   Assignment      → max 10  → 10%
 *   Research Project→ max 20  → 15%
 *   Final Exam      → max 100 → 25%
 *                               ────
 *                               100%
 */
public class MarksBean implements Serializable {

    private static final long serialVersionUID = 1L;

    // Identity
    private String rollNumber;
    private String username;
    private String subject;
    private String course;
    private int    semester;

    // Raw marks
    private double attendanceMarks;
    private double surpriseTest;
    private double mstMarks;
    private double assignmentMarks;
    private double researchProject;
    private double finalExam;

    // Computed
    private double totalPercentage;
    private String grade;

    /* ── No-arg constructor (JavaBean contract) ── */
    public MarksBean() {}

    /* ── Convenience constructor that auto-calculates ── */
    public MarksBean(double att, double st, double mst,
                     double asn, double prj, double fin) {
        this.attendanceMarks  = att;
        this.surpriseTest     = st;
        this.mstMarks         = mst;
        this.assignmentMarks  = asn;
        this.researchProject  = prj;
        this.finalExam        = fin;
        calculate();
    }

    /* ── Business logic ── */
    public void calculate() {
        this.totalPercentage =
            ((attendanceMarks  / 10.0)  * 10) +
            ((surpriseTest     / 20.0)  * 15) +
            ((mstMarks         / 30.0)  * 25) +
            ((assignmentMarks  / 10.0)  * 10) +
            ((researchProject  / 20.0)  * 15) +
            ((finalExam        / 100.0) * 25);

        this.grade = computeGrade(this.totalPercentage);
    }

    private String computeGrade(double pct) {
        if (pct >= 90) return "A+";
        if (pct >= 80) return "A";
        if (pct >= 70) return "B";
        if (pct >= 50) return "C";
        return "F";
    }

    /* ── Getters & Setters ── */
    public String getRollNumber()         { return rollNumber; }
    public void   setRollNumber(String r) { this.rollNumber = r; }

    public String getUsername()           { return username; }
    public void   setUsername(String u)   { this.username = u; }

    public String getSubject()            { return subject; }
    public void   setSubject(String s)    { this.subject = s; }

    public String getCourse()             { return course; }
    public void   setCourse(String c)     { this.course = c; }

    public int    getSemester()           { return semester; }
    public void   setSemester(int s)      { this.semester = s; }

    public double getAttendanceMarks()          { return attendanceMarks; }
    public void   setAttendanceMarks(double v)  { this.attendanceMarks = v; }

    public double getSurpriseTest()             { return surpriseTest; }
    public void   setSurpriseTest(double v)     { this.surpriseTest = v; }

    public double getMstMarks()                 { return mstMarks; }
    public void   setMstMarks(double v)         { this.mstMarks = v; }

    public double getAssignmentMarks()          { return assignmentMarks; }
    public void   setAssignmentMarks(double v)  { this.assignmentMarks = v; }

    public double getResearchProject()          { return researchProject; }
    public void   setResearchProject(double v)  { this.researchProject = v; }

    public double getFinalExam()                { return finalExam; }
    public void   setFinalExam(double v)        { this.finalExam = v; }

    public double getTotalPercentage()          { return totalPercentage; }
    public void   setTotalPercentage(double v)  { this.totalPercentage = v; }

    public String getGrade()                    { return grade; }
    public void   setGrade(String g)            { this.grade = g; }

    @Override
    public String toString() {
        return "MarksBean{username='" + username + "', subject='" + subject +
               "', total=" + String.format("%.2f", totalPercentage) + "%, grade=" + grade + "}";
    }
}
