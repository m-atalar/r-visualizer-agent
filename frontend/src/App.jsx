import React, { useState } from 'react';
import {
    LayoutDashboard, BarChart3, RefreshCw, Wand2, CheckCircle2,
    Activity, BoxSelect, GitCommitVertical, Dot, LineChart,
    Circle, Grid, Waves, Hexagon, BarChart2, UploadCloud
} from 'lucide-react';
import FileUpload from './components/FileUpload';
import ChartPreview from './components/ChartPreview';
import axios from 'axios';
import { cn } from './lib/utils';

const getChartIcon = (type) => {
    const t = String(type || '').toLowerCase();
    if (t.includes('histogram')) return <BarChart3 className="w-5 h-5" />;
    if (t.includes('density')) return <Activity className="w-5 h-5" />;
    if (t.includes('boxplot')) return <BoxSelect className="w-5 h-5" />;
    if (t.includes('violin')) return <GitCommitVertical className="w-5 h-5" />;
    if (t.includes('scatter')) return <Dot className="w-5 h-5" />;
    if (t.includes('line')) return <LineChart className="w-5 h-5" />;
    if (t.includes('bar')) return <BarChart2 className="w-5 h-5" />;
    if (t.includes('bubble')) return <Circle className="w-5 h-5" />;
    if (t.includes('heatmap')) return <Grid className="w-5 h-5" />;
    if (t.includes('ridgeline')) return <Waves className="w-5 h-5" />;
    if (t.includes('hexbin')) return <Hexagon className="w-5 h-5" />;
    return <BarChart3 className="w-5 h-5" />;
};

function App() {
    const [datasetId, setDatasetId] = useState(null);
    const [recommendations, setRecommendations] = useState([]);
    const [generatedCharts, setGeneratedCharts] = useState({});
    const [isGenerating, setIsGenerating] = useState(false);

    const handleUploadSuccess = (data) => {
        setDatasetId(data.dataset_id);
        setRecommendations(data.recommendations);
        setGeneratedCharts({});
    };

    const generateChart = async (rec) => {
        const key = `${rec.rule_no}-${rec.chart_type}`;
        if (generatedCharts[key]) return;

        setIsGenerating(true);
        try {
            const response = await axios.post(`http://localhost:8000/plot?dataset_id=${datasetId}`, {
                code_snippet: rec.code_snippet
            });

            setGeneratedCharts(prev => ({
                ...prev,
                [key]: {
                    image: response.data.image,
                    ...rec
                }
            }));
        } catch (error) {
            console.error("Failed to generate chart:", error);
        } finally {
            setIsGenerating(false);
        }
    };

    const generateAll = async () => {
        setIsGenerating(true);
        for (const rec of recommendations) {
            await generateChart(rec);
        }
        setIsGenerating(false);
    };

    return (
        <div className="min-h-screen flex flex-col font-sans text-slate-900">
            {/* Navbar */}
            <nav className="sticky top-0 z-50 glass-panel m-4 mb-0 px-6 py-3 flex items-center justify-between">
                <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-indigo-500 to-purple-600 text-white flex items-center justify-center shadow-lg shadow-indigo-500/30">
                        <BarChart3 className="w-6 h-6" />
                    </div>
                    <div>
                        <h1 className="font-bold text-lg tracking-tight text-slate-800">R-Visualizer</h1>
                        <p className="text-[10px] font-medium text-slate-500 uppercase tracking-wider">Agentic BI</p>
                    </div>
                </div>

                {datasetId && (
                    <div className="flex items-center gap-3 animate-in fade-in slide-in-from-top-4 duration-500">
                        <button
                            onClick={() => { setDatasetId(null); setRecommendations([]); setGeneratedCharts({}); }}
                            className="text-sm font-medium text-slate-500 hover:text-slate-800 transition-colors px-4 py-2 hover:bg-slate-100 rounded-lg"
                        >
                            New Upload
                        </button>
                        <button
                            onClick={generateAll}
                            disabled={isGenerating}
                            className="flex items-center gap-2 bg-slate-900 text-white px-5 py-2.5 rounded-xl hover:bg-slate-800 transition-all shadow-lg shadow-slate-900/20 disabled:opacity-50 hover:scale-105 active:scale-95"
                        >
                            {isGenerating ? <RefreshCw className="w-4 h-4 animate-spin" /> : <Wand2 className="w-4 h-4" />}
                            Generate All
                        </button>
                    </div>
                )}
            </nav>

            {/* Main Content Area */}
            <main className="flex-1 max-w-[1600px] w-full mx-auto p-6 relative">
                {!datasetId ? (
                    // Hero / Upload Section
                    <div className="absolute inset-0 flex flex-col items-center justify-center p-6 animate-in fade-in zoom-in duration-500">
                        <div className="text-center space-y-6 max-w-2xl mx-auto mb-12">
                            <h2 className="text-5xl md:text-6xl font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-slate-900 via-indigo-800 to-slate-900 tracking-tight leading-tight">
                                Visualize your data <br /> in seconds.
                            </h2>
                            <p className="text-lg text-slate-600 max-w-lg mx-auto leading-relaxed">
                                Drop your dataset and let our AI architect the perfect visualization strategy using R & ggplot2.
                            </p>
                            <div className="flex items-center justify-center gap-2 text-sm font-medium text-indigo-600 bg-indigo-50 py-1 px-3 rounded-full w-fit mx-auto">
                                <BarChart3 className="w-4 h-4" />
                                15+ Chart Types Supported
                            </div>
                        </div>

                        <div className="w-full max-w-md glass-panel p-2 transform hover:scale-[1.02] transition-transform duration-500">
                            <FileUpload onUploadSuccess={handleUploadSuccess} />
                        </div>
                    </div>
                ) : (
                    // Dashboard Section
                    <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 h-full animate-in fade-in slide-in-from-bottom-8 duration-700">
                        {/* Sidebar */}
                        <div className="lg:col-span-3 space-y-6">
                            <div className="glass-panel p-5 h-[calc(100vh-140px)] overflow-y-auto custom-scrollbar">
                                <div className="flex items-center justify-between mb-6 sticky top-0 bg-white/95 backdrop-blur-sm py-2 z-10 border-b border-slate-100">
                                    <h2 className="font-bold text-slate-800 flex items-center gap-2">
                                        <LayoutDashboard className="w-5 h-5 text-indigo-600" />
                                        Suggested Charts
                                    </h2>
                                    <span className="text-xs font-bold bg-indigo-50 text-indigo-600 px-2.5 py-1 rounded-full border border-indigo-100">
                                        {recommendations.length}
                                    </span>
                                </div>

                                <div className="space-y-3 pb-4">
                                    {recommendations.map((rec, idx) => {
                                        const key = `${rec.rule_no}-${rec.chart_type}`;
                                        const isGenerated = !!generatedCharts[key];

                                        return (
                                            <div
                                                key={idx}
                                                onClick={() => generateChart(rec)}
                                                className={cn(
                                                    "group p-4 rounded-2xl border transition-all cursor-pointer relative overflow-hidden",
                                                    isGenerated
                                                        ? "bg-indigo-50/50 border-indigo-200"
                                                        : "bg-white border-slate-100 hover:border-indigo-300 hover:shadow-md hover:shadow-indigo-100"
                                                )}
                                            >
                                                <div className="flex justify-between items-start mb-3">
                                                    <div className={cn(
                                                        "p-2 rounded-lg transition-colors",
                                                        isGenerated ? "bg-indigo-100 text-indigo-600" : "bg-slate-50 text-slate-500 group-hover:bg-indigo-50 group-hover:text-indigo-600"
                                                    )}>
                                                        {getChartIcon(rec.chart_type)}
                                                    </div>
                                                    {isGenerated && <CheckCircle2 className="w-5 h-5 text-indigo-600" />}
                                                </div>

                                                <h3 className="font-bold text-slate-800 mb-1 group-hover:text-indigo-700 transition-colors">
                                                    {rec.chart_type}
                                                </h3>
                                                <p className="text-xs text-slate-500 leading-relaxed line-clamp-2">
                                                    {rec.reasoning}
                                                </p>
                                            </div>
                                        );
                                    })}
                                </div>
                            </div>
                        </div>

                        {/* Main Grid */}
                        <div className="lg:col-span-9">
                            <div className="grid grid-cols-1 md:grid-cols-2 gap-6 pb-20">
                                {Object.values(generatedCharts).length === 0 ? (
                                    <div className="col-span-full h-[60vh] flex flex-col items-center justify-center text-slate-400 glass-panel border-2 border-dashed border-slate-200/50">
                                        <div className="w-20 h-20 rounded-full bg-slate-50 flex items-center justify-center mb-6 animate-pulse">
                                            <Wand2 className="w-10 h-10 text-slate-300" />
                                        </div>
                                        <p className="text-lg font-medium text-slate-500">Select a chart type to generate visualization</p>
                                        <p className="text-sm text-slate-400 mt-2">AI-powered R generation</p>
                                    </div>
                                ) : (
                                    Object.values(generatedCharts).map((chart, idx) => (
                                        <div key={idx} className="aspect-[4/3] animate-in zoom-in duration-300">
                                            <ChartPreview
                                                imageBase64={chart.image}
                                                title={chart.chart_type}
                                                description={chart.reasoning}
                                            />
                                        </div>
                                    ))
                                )}
                            </div>
                        </div>
                    </div>
                )}
            </main>
        </div>
    );
}

export default App;
