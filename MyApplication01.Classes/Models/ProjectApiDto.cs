using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace MyApplication01.Classes
{
    public class ProjectApiDto
    {
        public int ProjectId { get; set; }
        public int CategoryId { get; set; }
        public string CategoryName { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string AreaSpec { get; set; }
        public string ImageUrl { get; set; }
        public int EstimatedDurationMonths { get; set; }
        public decimal EstimatedConstructionCostINR { get; set; }
        public decimal BookingFeeINR { get; set; }
        public decimal CancellationDeductionPct { get; set; }
        public string LocationScope { get; set; }
    }
}