class ComplaintBoardData {
  static const pageTitle = "Complaint Board";
  static const sectionTitle = "Number of Client's Complaints";
  static const tagline = "WE BELIEVE THAT TRANSPARENCY IS NEEDED TO CREATE TRUST";
  static const monthEnd = "October 2025";

  static const monthlySummary = {
    "heading": "Data for the month ending October 2025",
    "columns": ["receivedFrom", "pendingEndOfMonth", "received", "resolved", "totalPending", "pendingMoreThan3Months", "avgResolutionDays"],
    "rows": [
      {"id": 1, "receivedFrom": "Directly from Investors", "pendingEndOfMonth": 0, "received": 0, "resolved": 0, "totalPending": 0, "pendingMoreThan3Months": 0, "avgResolutionDays": 0},
      {"id": 2, "receivedFrom": "Sebi Scores", "pendingEndOfMonth": 2, "received": 0, "resolved": 1, "totalPending": 1, "pendingMoreThan3Months": 0, "avgResolutionDays": 15},
      {"id": 3, "receivedFrom": "Other Sources (If Any)", "pendingEndOfMonth": 0, "received": 0, "resolved": 0, "totalPending": 0, "pendingMoreThan3Months": 0, "avgResolutionDays": 0},
      {"id": 4, "receivedFrom": "Grand Total", "pendingEndOfMonth": 0, "received": 3, "resolved": 2, "totalPending": 1, "pendingMoreThan3Months": 0, "avgResolutionDays": 15, "isTotal": true},
    ],
    "note": "Average Resolution time is the sum total of time taken to resolve each complaint in days, in the current month divided by total number of complaints resolved in the current month.",
  };

  static const monthlyTrend = {
    "heading": "Trend of Monthly Disposal of Complaints",
    "financialYear": "2025-2026",
    "columns": ["month", "carriedForward", "received", "resolved", "pending"],
    "rows": [
      {"id": 1, "month": "April-2025", "carriedForward": 4, "received": 13, "resolved": 2, "pending": 15},
      {"id": 2, "month": "May-2025", "carriedForward": 15, "received": 2, "resolved": 17, "pending": 0},
      {"id": 3, "month": "June-2025", "carriedForward": 0, "received": 3, "resolved": 2, "pending": 1},
      {"id": 4, "month": "July-2025", "carriedForward": 1, "received": 9, "resolved": 6, "pending": 4},
      {"id": 5, "month": "Aug-2025", "carriedForward": 4, "received": 2, "resolved": 5, "pending": 1},
      {"id": 6, "month": "Sep-2025", "carriedForward": 1, "received": 2, "resolved": 1, "pending": 2},
      {"id": 7, "month": "Oct-2025", "carriedForward": 2, "received": 0, "resolved": 1, "pending": 1},
    ],
    "notes": ["*Inclusive of complaints of previous years resolved in the current year.", "*Inclusive of complaints pending as on the last day of the year."],
  };

  static const annualTrend = {
    "heading": "Trend of Annual Disposal of Complaints",
    "columns": ["year", "carriedForward", "received", "resolved", "pending"],
    "rows": [
      {"id": 1, "year": "2022-23", "carriedForward": 0, "received": 2, "resolved": 2, "pending": 0},
      {"id": 2, "year": "2023-24", "carriedForward": 0, "received": 12, "resolved": 12, "pending": 0},
      {"id": 3, "year": "2024-25", "carriedForward": 0, "received": 29, "resolved": 26, "pending": 3},
      {"id": 4, "year": "Grand Total", "carriedForward": 0, "received": 43, "resolved": 40, "pending": 3, "isTotal": true},
    ],
    "notes": ["*Inclusive of complaints of previous years resolved in the current year.", "*Inclusive of complaints pending as on the last day of the year."],
  };

  static const complianceAudit = {
    "heading": "Disclosure of Status of Compliance Audit Report",
    "reference": "In accordance with Regulation 25(3) of the SEBI (Research Analysts) Regulations, 2014, and SEBI circular SEBI/HO/MIRSD/MIRSD-PoD-1/P/CIR/2025/004 dated January 08, 2025.",
    "columns": ["financialYear", "status", "remarks"],
    "rows": [
      {"id": 1, "financialYear": "FY 2022-23", "status": "Complied", "remarks": "NA"},
      {"id": 2, "financialYear": "FY 2023-24", "status": "Complied", "remarks": "NA"},
      {"id": 3, "financialYear": "FY 2024-25", "status": "Complied", "remarks": "NA"},
    ],
    "notes": ["*Inclusive of complaints of previous years resolved in the current year.", "*Inclusive of complaints pending as on the last day of the year."],
  };
}
