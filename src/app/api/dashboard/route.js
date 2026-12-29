import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET() {
  try {
    const [kpiResult, recentIncidents, recentActivity] = await Promise.all([
      query(`
        SELECT
          (SELECT COUNT(*) FROM dbo.Indicators WHERE Status = N'Active') AS activeIndicators,
          (SELECT COUNT(*) FROM dbo.Incidents WHERE Status IN (N'Open', N'In Progress')) AS openIncidents,
          (SELECT COUNT(*) FROM dbo.Investigations WHERE Status IN (N'Open', N'Active')) AS activeInvestigations,
          (SELECT COUNT(*) FROM dbo.Assets WHERE Status = N'Active') AS monitoredAssets
      `),
      query(`
        SELECT TOP 5
          i.IncidentID,
          i.IncidentCode,
          i.Title,
          i.Category,
          i.Severity,
          i.Status,
          i.ReportedAt,
          u.FullName AS AssignedTo
        FROM dbo.Incidents i
        LEFT JOIN dbo.Users u ON i.AssignedToUserID = u.UserID
        ORDER BY i.ReportedAt DESC
      `),
      query(`
        SELECT TOP 6
          a.AuditLogID,
          a.ActionType,
          a.EntityName,
          a.EntityRecordID,
          a.Details,
          a.CreatedAt,
          u.FullName AS ActorName
        FROM dbo.AuditLogs a
        INNER JOIN dbo.Users u ON a.UserID = u.UserID
        ORDER BY a.CreatedAt DESC
      `),
    ]);

    return NextResponse.json({
      kpis: kpiResult.recordset[0] || {
        activeIndicators: 0,
        openIncidents: 0,
        activeInvestigations: 0,
        monitoredAssets: 0,
      },
      recentIncidents: recentIncidents.recordset,
      recentActivity: recentActivity.recordset,
    });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
