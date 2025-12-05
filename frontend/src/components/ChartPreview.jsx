import React from 'react';
import { Download, Maximize2 } from 'lucide-react';

const ChartPreview = ({ imageBase64, title, description }) => {
    if (!imageBase64) return null;

    const handleDownload = () => {
        try {
            // Convert base64 to blob
            const byteCharacters = atob(imageBase64);
            const byteNumbers = new Array(byteCharacters.length);
            for (let i = 0; i < byteCharacters.length; i++) {
                byteNumbers[i] = byteCharacters.charCodeAt(i);
            }
            const byteArray = new Uint8Array(byteNumbers);
            const blob = new Blob([byteArray], { type: 'image/png' });

            // Create download link
            const url = window.URL.createObjectURL(blob);
            const link = document.createElement('a');
            link.href = url;
            const safeTitle = String(title || 'chart');
            link.download = `${safeTitle.replace(/\s+/g, '_').toLowerCase()}.png`;
            document.body.appendChild(link);
            link.click();

            // Cleanup
            document.body.removeChild(link);
            window.URL.revokeObjectURL(url);
        } catch (e) {
            console.error("Download failed:", e);
            alert("Download failed. See console for details.");
        }
    };

    return (
        <div className="glass-panel p-4 flex flex-col h-full animate-in fade-in zoom-in duration-500">
            <div className="flex items-center justify-between mb-4">
                <div>
                    <h3 className="font-semibold text-slate-800">{title}</h3>
                    <p className="text-xs text-slate-500">{description}</p>
                </div>
                <button
                    onClick={handleDownload}
                    className="p-2 hover:bg-slate-100 rounded-lg transition-colors text-slate-600 hover:text-accent"
                    title="Download Chart"
                >
                    <Download className="w-5 h-5" />
                </button>
            </div>

            <div className="flex-1 bg-white rounded-lg border border-slate-100 flex items-center justify-center overflow-hidden relative group">
                <img
                    src={`data:image/png;base64,${imageBase64}`}
                    alt={title}
                    className="max-w-full max-h-full object-contain transition-transform duration-300 group-hover:scale-105"
                />
            </div>
        </div>
    );
};

export default ChartPreview;
