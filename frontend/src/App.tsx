import { useState } from 'react'
import './App.css'

type RecallReport = {
  recallId: string
  materialBatchId: string
  reason: string
  affectedProductionBatches: number
  affectedFinishedProducts: number
  affectedShipmentTrackingNumbers: string[]
  status: string
}

type TraceNode = { id: string, node_type: string }

function App() {
  const [batchId, setBatchId] = useState('f37079d6-c351-4d38-853b-c4ff2c619998')
  const [report, setReport] = useState<RecallReport | null>(null)
  const [traceNodes, setTraceNodes] = useState<TraceNode[]>([])
  const [riskData, setRiskData] = useState<any[]>([])
  const [loading, setLoading] = useState(false)

  const simulateRecall = async () => {
    setLoading(true)
    setReport(null)
    setTraceNodes([])
    try {
      const recallRes = await fetch(`/api/recalls?materialBatchId=${batchId}&reason=Contamination`, { method: 'POST' })
      const recall = await recallRes.json()
      
      const reportRes = await fetch(`/api/recalls/${recall.id}/report`)
      const reportData = await reportRes.json()
      setReport(reportData)

      const traceRes = await fetch(`/api/trace/material/${batchId}/forward`)
      const traceData = await traceRes.json()
      setTraceNodes(traceData.nodes)
    } catch (err) {
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  const loadRisk = async () => {
    const res = await fetch('/api/analytics/supplier-risk')
    const data = await res.json()
    setRiskData(data.top_risky_suppliers)
  }

  return (
    <div className="dashboard">
      <header>
        <h1>SupplyTrace Platform</h1>
        <p>End-to-End Provenance & Recall Simulation</p>
      </header>
      <div className="grid">
        <div className="card">
          <h2>Recall Simulator</h2>
          <p>Enter a Material Batch ID to trigger a recall.</p>
          <input type="text" value={batchId} onChange={(e) => setBatchId(e.target.value)} placeholder="Material Batch UUID" />
          <button onClick={simulateRecall} disabled={loading}>
            {loading ? 'Simulating...' : 'Simulate Recall'}
          </button>
          {report && (
            <div className="result">
              <h3 style={{color: '#d32f2f'}}>⚠️ Recall Impact Report</h3>
              <ul>
                <li><strong>Affected Production Batches:</strong> {report.affectedProductionBatches}</li>
                <li><strong>Affected Finished Products:</strong> {report.affectedFinishedProducts}</li>
                <li>
                  <strong>Affected Shipments ({report.affectedShipmentTrackingNumbers.length}):</strong>
                  <div className="scroll-box">
                    {report.affectedShipmentTrackingNumbers.map(t => <span key={t} className="badge">{t}</span>)}
                  </div>
                </li>
              </ul>
            </div>
          )}
          {traceNodes.length > 0 && (
            <div className="result">
              <h3>Forward Graph Traversal</h3>
              <p>Traced from Material Batch → down to Shipments:</p>
              <div className="scroll-box">
                {traceNodes.map((n, i) => (
                  <div key={i} className="node">
                    <span className="type">{n.node_type}</span> {n.id.substring(0,8)}...
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
        <div className="card">
          <h2>Supplier Risk Analytics</h2>
          <p>Fetched from the Python Microservice.</p>
          <button onClick={loadRisk} style={{marginBottom: '1rem', background: '#1976d2'}}>Load Analytics</button>
          {riskData.length > 0 && (
            <table>
              <thead><tr><th>Supplier</th><th>Recall Count</th></tr></thead>
              <tbody>
                {riskData.map((r, i) => (
                  <tr key={i}><td>{r.supplier_name}</td><td style={{color: 'red', fontWeight: 'bold'}}>{r.recall_count}</td></tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </div>
  )
}

export default App