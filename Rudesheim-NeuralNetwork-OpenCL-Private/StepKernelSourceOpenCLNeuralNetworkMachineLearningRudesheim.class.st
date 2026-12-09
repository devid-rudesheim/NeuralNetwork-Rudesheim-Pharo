"
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheim generates the OpenCL C source of one element-wise step kernel from a StepFunction: out[i] = x - ( expression ), with x the current parameter and d its gradient. The StepFunction knows only its kernelName, its expression and its extra arguments; the skeleton lives here, so the StepFunction knows nothing about OpenCL C boilerplate.

The generated source is passed to the program cache as its own program (fromSources: { source }), so identical sources are compiled once, and the existing kernelSource of OpenCLNeuralNetworkMachineLearningRudesheim stays untouched. Argument names must not collide with the skeleton's own names; that is checked here. The expression comes only from StepFunction classes of this image, never from external input.
"
Class {
	#name : 'StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheim',
	#superclass : 'Object',
	#traits : 'TShouldntNewRudesheim',
	#classTraits : 'TShouldntNewRudesheim classTrait',
	#category : 'Rudesheim-NeuralNetwork-OpenCL-Private',
	#package : 'Rudesheim-NeuralNetwork-OpenCL-Private'
}

{ #category : 'accessing' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheim class >> reservedNames [
	^ #( 'w' 'g' 'out' 'i' 'x' 'd' 'count' ).
]

{ #category : 'accessing' }
StepKernelSourceOpenCLNeuralNetworkMachineLearningRudesheim class >> sourceFor: aStepFunction [
	|
		extraArguments
		extraDeclarations
	|

	extraArguments := aStepFunction arguments.

	extraArguments
		do:
		[ :each |
			(
				self reservedNames
					includes:	each name
			)
				ifTrue:
				[
					self
						error:	'Step argument name collides with the kernel skeleton: ' , each name.
				].
		].

	extraDeclarations :=
		extraArguments
			inject:	''
			into:
			[ :declarations :each |
				declarations , ', ' , each declaration.
			].

	^ String
		streamContents:
		[ :stream |
			stream
				nextPutAll:	'kernel void ';
				nextPutAll:	aStepFunction kernelName;
				lf;
				nextPutAll:	'(';
				lf;
				tab;
				nextPutAll:	'global const float* w,';
				lf;
				tab;
				nextPutAll:	'global const float* g,';
				lf;
				tab;
				nextPutAll:	'global float* out,';
				lf;
				tab;
				nextPutAll:	'uint count';
				nextPutAll:	extraDeclarations;
				lf;
				nextPutAll:	')';
				lf;
				nextPutAll:	'{';
				lf;
				tab;
				nextPutAll:	'uint i = get_global_id( 0 );';
				lf;
				lf;
				tab;
				nextPutAll:	'if( i < count )';
				lf;
				tab;
				nextPutAll:	'{';
				lf;
				tab;
				tab;
				nextPutAll:	'float x = w[i];';
				lf;
				tab;
				tab;
				nextPutAll:	'float d = g[i];';
				lf;
				lf;
				tab;
				tab;
				nextPutAll:	'out[i] = x - ( ';
				nextPutAll:	aStepFunction expression;
				nextPutAll:	' );';
				lf;
				tab;
				nextPutAll:	'}';
				lf;
				nextPutAll:	'}';
				lf.
		].
]
