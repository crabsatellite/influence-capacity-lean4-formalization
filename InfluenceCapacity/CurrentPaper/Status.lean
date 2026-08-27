import InfluenceCapacity.CurrentPaper.Ledger

namespace InfluenceCapacity.CurrentPaper.Ledger

theorem currentPaper_status_gate :
    currentPaperEntries.length = 17 ∧
      currentPaperLabels.Nodup ∧
      currentPaperUnfinished.length = 0 ∧
      currentPaperClosed.length = 17 ∧
      currentPaperScopeOnly.length = 3 := by
  exact ⟨currentPaper_count, currentPaper_labels_nodup,
    currentPaper_no_unfinished, currentPaper_all_closed,
    currentPaper_scope_count⟩

#eval IO.println (s!"current-paper theorem map: entries={currentPaperEntries.length} " ++
  s!"closed={currentPaperClosed.length} " ++
  s!"unfinished={currentPaperUnfinished.length} " ++
  s!"scopeOnly={currentPaperScopeOnly.length}")

#eval currentPaperEntries.forM fun entry =>
  IO.println s!"current-paper binding={entry.label}|{entry.binding}"

end InfluenceCapacity.CurrentPaper.Ledger
