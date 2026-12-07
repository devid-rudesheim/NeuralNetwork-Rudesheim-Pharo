Extension { #name : 'SGDStepFunctionNeuralNetworkMachineLearningRudesheim' }

{ #category : '*Rudesheim-NeuralNetwork-OpenCL-Private' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> arguments [
	"Extra scalar kernel arguments: the learning rate goes in as an argument (not into
	the source), so changing it never recompiles the kernel."
	^
	{
		StepArgumentOpenCLNeuralNetworkMachineLearningRudesheim
			name:	'eta'
			cTypeName:	'float'
			parameterType:	TFBasicType float
			value:	self learningRate
	}.
]

{ #category : '*Rudesheim-NeuralNetwork-OpenCL-Private' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> expression [
	"The same formula as valueFrom:gradient:, in OpenCL C, over x (parameter), d (gradient) and the arguments."
	^ 'eta * d'.
]

{ #category : '*Rudesheim-NeuralNetwork-OpenCL-Private' }
SGDStepFunctionNeuralNetworkMachineLearningRudesheim >> kernelName [
	^ 'ApplySgdStep'.
]
