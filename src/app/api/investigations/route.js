import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET() {
  try {
    const result = await query(`
      SELECT
        inv.InvestigationID,
        inv.InvestigationCode,
        inv.IncidentID,
        inc.IncidentCode,
        inv.Title,
        inv.Status,
        inv.Summary,
        inv.StartedAt,
        inv.CompletedAt,
        u.FullName AS AssignedAnalyst
      FROM dbo.Investigations inv
      LEFT JOIN dbo.Incidents inc ON inv.IncidentID = inc.IncidentID
      LEFT JOIN dbo.Users u ON inv.AssignedAnalystID = u.UserID
      ORDER BY inv.StartedAt DESC
    `);
    return NextResponse.json({ investigations: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}

export async function POST(request) {
  try {
    const body = await request.json();
    const {
      investigationCode,
      incidentId,
      incidentCode,
      assignedAnalystId = null,
      title,
      status = 'In Progress',
      summary = '',
    } = body;

    if (!title || (!incidentId && !incidentCode)) {
      return NextResponse.json(
        { error: 'title and incidentId (or incidentCode) are required.' },
        { status: 400 }
      );
    }

    let resolvedIncidentId = incidentId;
    if (!resolvedIncidentId && incidentCode) {
      const incRes = await query(
        'SELECT TOP 1 IncidentID FROM dbo.Incidents WHERE IncidentCode = @incidentCode',
        { incidentCode }
      );
      resolvedIncidentId = incRes.recordset[0]?.IncidentID;
      if (!resolvedIncidentId) {
        return NextResponse.json(
          { error: `Incident not found for code: ${incidentCode}` },
          { status: 404 }
        );
      }
    }

    let resolvedAnalystId = assignedAnalystId;
    if (!resolvedAnalystId) {
      const userRes = await query(
        'SELECT TOP 1 UserID FROM dbo.Users ORDER BY UserID ASC'
      );
      resolvedAnalystId = userRes.recordset[0]?.UserID;
      if (!resolvedAnalystId) {
        return NextResponse.json(
          { error: 'No users found in dbo.Users to assign as AssignedAnalystID.' },
          { status: 400 }
        );
      }
    }

    const reportRes = await query(
      'SELECT TOP 1 ReportID FROM dbo.ThreatReports ORDER BY ReportID ASC'
    );
    const resolvedReportId = reportRes.recordset[0]?.ReportID ?? 1;

    const code =
      investigationCode ||
      `INV-${String(Math.floor(100 + Math.random() * 900))}`;

    const result = await query(
      `
      BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Investigations (InvestigationCode, IncidentID, ReportID, AssignedAnalystID, Title, Status, Summary)
        OUTPUT INSERTED.*
        VALUES (@investigationCode, @incidentId, @reportId, @assignedAnalystId, @title, @status, @summary);

        UPDATE dbo.Incidents
        SET Status = N'Investigating',
            AssignedToUserID = COALESCE(@assignedAnalystId, AssignedToUserID),
            UpdatedAt = SYSUTCDATETIME()
        WHERE IncidentID = @incidentId;

        COMMIT TRANSACTION;
      END TRY
      BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
      END CATCH
      `,
      {
        investigationCode: code,
        incidentId: resolvedIncidentId,
        reportId: resolvedReportId,
        assignedAnalystId: resolvedAnalystId,
        title,
        status,
        summary,
      }
    );

    return NextResponse.json(
      { investigation: result.recordset[0] },
      { status: 201 }
    );
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
