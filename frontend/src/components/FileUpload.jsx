import React, { useState, useRef } from 'react';
import { Upload, FileSpreadsheet, Loader2 } from 'lucide-react';
import { cn } from '../lib/utils';
import axios from 'axios';

const FileUpload = ({ onUploadSuccess }) => {
    const [isDragging, setIsDragging] = useState(false);
    const [isUploading, setIsUploading] = useState(false);
    const fileInputRef = useRef(null);

    const handleDragOver = (e) => {
        e.preventDefault();
        setIsDragging(true);
    };

    const handleDragLeave = (e) => {
        e.preventDefault();
        setIsDragging(false);
    };

    const handleDrop = (e) => {
        e.preventDefault();
        setIsDragging(false);
        const files = e.dataTransfer.files;
        if (files.length > 0) {
            uploadFile(files[0]);
        }
    };

    const handleFileSelect = (e) => {
        if (e.target.files.length > 0) {
            uploadFile(e.target.files[0]);
        }
    };

    const uploadFile = async (file) => {
        setIsUploading(true);
        const formData = new FormData();
        formData.append('file', file);

        try {
            // Assuming backend is running on port 8000
            const response = await axios.post('http://localhost:8000/upload', formData, {
                headers: {
                    'Content-Type': 'multipart/form-data',
                },
            });
            onUploadSuccess(response.data);
        } catch (error) {
            console.error("Upload failed:", error);
            const errorMessage = error.response?.data?.error || error.message || "Unknown error";
            alert(`Upload failed: ${errorMessage}`);
        } finally {
            setIsUploading(false);
        }
    };

    return (
        <div
            className={cn(
                "relative border-2 border-dashed rounded-xl p-12 transition-all duration-300 ease-in-out flex flex-col items-center justify-center cursor-pointer group",
                isDragging ? "border-accent bg-accent/5 scale-[1.02]" : "border-slate-300 hover:border-accent/50 hover:bg-slate-50",
                isUploading && "pointer-events-none opacity-50"
            )}
            onDragOver={handleDragOver}
            onDragLeave={handleDragLeave}
            onDrop={handleDrop}
            onClick={() => fileInputRef.current?.click()}
        >
            <input
                type="file"
                ref={fileInputRef}
                className="hidden"
                accept=".csv,.xlsx,.xls"
                onChange={handleFileSelect}
            />

            <div className="bg-slate-100 p-4 rounded-full mb-4 group-hover:bg-accent/10 transition-colors">
                {isUploading ? (
                    <Loader2 className="w-8 h-8 text-accent animate-spin" />
                ) : (
                    <Upload className="w-8 h-8 text-slate-400 group-hover:text-accent transition-colors" />
                )}
            </div>

            <h3 className="text-lg font-medium text-slate-700 mb-1">
                {isUploading ? "Analyzing..." : "Drop your file here"}
            </h3>
            <p className="text-sm text-slate-500 text-center">
                CSV or Excel
            </p>

            <div className="mt-6 flex items-center gap-2 text-xs text-slate-400">
                <FileSpreadsheet className="w-4 h-4" />
                <span>Supports .csv, .xlsx</span>
            </div>
        </div>
    );
};

export default FileUpload;
