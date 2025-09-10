import * as vscode from 'vscode';
import * as path from 'path';
import * as fs from 'fs';
import { exec } from 'child_process';
import { promisify } from 'util';

const execAsync = promisify(exec);

export function activate(context: vscode.ExtensionContext) {
    
    // Create a new status bar item
    let togglePanelItem = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Left, 100);

    // Function to update the status bar item
    function updateStatusBarItem() {
        // Always show "Toggle Panel" - simple and consistent
        togglePanelItem.text = "$(terminal) Toggle Panel";
        togglePanelItem.tooltip = "Click to toggle bottom panel";
    }

    // Initialize the status bar item
    updateStatusBarItem();

    // Register a command to be triggered when the item is clicked
    let commandId = 'extension.togglePanel';
    let disposable = vscode.commands.registerCommand(commandId, () => {
        // Hide/show the entire bottom panel (terminal, problems, output, etc.)
        vscode.commands.executeCommand('workbench.action.togglePanel');
    });

    // Assign the command to the status bar item
    togglePanelItem.command = commandId;

    // Make the status bar item visible
    togglePanelItem.show();

    // Helper function to check if UV is available
    async function isUvAvailable(): Promise<boolean> {
        try {
            await execAsync('uv --version');
            return true;
        } catch (error) {
            return false;
        }
    }

    // Helper function to show UV installation prompt
    function showUvInstallationPrompt() {
        vscode.window.showErrorMessage(
            'UV is not installed or not available in PATH. UV is required for Python project management.',
            'Install UV', 'Learn More', 'Use Python Instead'
        ).then(selection => {
            if (selection === 'Install UV') {
                vscode.env.openExternal(vscode.Uri.parse('https://docs.astral.sh/uv/getting-started/installation/'));
            } else if (selection === 'Learn More') {
                vscode.env.openExternal(vscode.Uri.parse('https://docs.astral.sh/uv/'));
            } else if (selection === 'Use Python Instead') {
                vscode.window.showInformationMessage(
                    'Consider using the built-in Python extension for running Python files with the standard Python interpreter.'
                );
            }
        });
    }

    // Helper function to run with Python fallback
    function runWithPythonFallback(filePath: string, useModule: boolean = false, modulePath?: string) {
        // Use active terminal or create new one if none exists
        let terminal = vscode.window.activeTerminal;
        if (!terminal) {
            terminal = vscode.window.createTerminal(useModule ? 'python -m' : 'python');
        }
        if (useModule && modulePath) {
            terminal.sendText(`python -m ${modulePath}`);
        } else {
            terminal.sendText(`python "${filePath}"`);
        }
        terminal.show();
    }

    // Helper function to find project root
    function findProjectRoot(filePath: string): string {
        let currentDir = path.dirname(filePath);
        
        while (currentDir !== path.dirname(currentDir)) {
            // Check for project indicators
            if (fs.existsSync(path.join(currentDir, 'pyproject.toml')) ||
                fs.existsSync(path.join(currentDir, 'setup.py')) ||
                fs.existsSync(path.join(currentDir, '.git'))) {
                return currentDir;
            }
            currentDir = path.dirname(currentDir);
        }
        
        // If no project root found, use workspace root or file directory
        return vscode.workspace.workspaceFolders?.[0]?.uri.fsPath || path.dirname(filePath);
    }

    // Helper function to convert file path to module path
    function filePathToModulePath(filePath: string, projectRoot: string): string {
        const relativePath = path.relative(projectRoot, filePath);
        return relativePath.replace(/\//g, '.').replace(/\.py$/, '');
    }

    // Register uv run command
    let uvRunDisposable = vscode.commands.registerCommand('extension.uvRun', async (uri: vscode.Uri) => {
        if (uri && uri.fsPath) {
            const filePath = uri.fsPath;
            
            // Check if UV is available
            if (await isUvAvailable()) {
                // Use active terminal or create new one if none exists
                let terminal = vscode.window.activeTerminal;
                if (!terminal) {
                    terminal = vscode.window.createTerminal('uv run');
                }
                terminal.sendText(`uv run "${filePath}"`);
                terminal.show();
            } else {
                // Show installation prompt and offer Python fallback
                const choice = await vscode.window.showErrorMessage(
                    'UV is not installed. Would you like to run with Python instead?',
                    'Install UV', 'Use Python', 'Cancel'
                );
                
                if (choice === 'Install UV') {
                    vscode.env.openExternal(vscode.Uri.parse('https://docs.astral.sh/uv/getting-started/installation/'));
                } else if (choice === 'Use Python') {
                    runWithPythonFallback(filePath);
                }
            }
        }
    });

    // Register uv run -m command
    let uvRunModuleDisposable = vscode.commands.registerCommand('extension.uvRunModule', async (uri: vscode.Uri) => {
        if (uri && uri.fsPath) {
            const filePath = uri.fsPath;
            
            // Check if UV is available
            if (await isUvAvailable()) {
                const projectRoot = findProjectRoot(filePath);
                const modulePath = filePathToModulePath(filePath, projectRoot);
                
                // Use active terminal or create new one if none exists
                let terminal = vscode.window.activeTerminal;
                if (!terminal) {
                    terminal = vscode.window.createTerminal('uv run -m');
                }
                terminal.sendText(`uv run -m ${modulePath}`);
                terminal.show();
            } else {
                // Show installation prompt and offer Python fallback
                const choice = await vscode.window.showErrorMessage(
                    'UV is not installed. Would you like to run as module with Python instead?',
                    'Install UV', 'Use Python', 'Cancel'
                );
                
                if (choice === 'Install UV') {
                    vscode.env.openExternal(vscode.Uri.parse('https://docs.astral.sh/uv/getting-started/installation/'));
                } else if (choice === 'Use Python') {
                    const projectRoot = findProjectRoot(filePath);
                    const modulePath = filePathToModulePath(filePath, projectRoot);
                    runWithPythonFallback(filePath, true, modulePath);
                }
            }
        }
    });

    // Add to subscriptions for proper cleanup
    context.subscriptions.push(disposable, togglePanelItem, uvRunDisposable, uvRunModuleDisposable);
}

// This method is called when your extension is deactivated
export function deactivate() {}